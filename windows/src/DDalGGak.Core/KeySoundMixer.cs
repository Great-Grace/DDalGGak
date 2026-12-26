namespace DDalGGak.Core;

/// <summary>
/// Fixed pool of voices mixed into interleaved stereo float frames. The keyboard hook calls
/// <see cref="Trigger"/>; the audio thread calls <see cref="Read"/>. When every voice is busy the
/// oldest one is replaced, like the round-robin voice pool in AVAudioEngineKeySoundPlayer.
/// </summary>
public sealed class KeySoundMixer
{
    public const int DefaultVoiceCount = 24;

    private struct Voice
    {
        public float[]? Samples;
        public double Position;
        public float Rate;
        public float Left;
        public float Right;
    }

    private readonly Voice[] _voices;
    private readonly Lock _lock = new();
    private int _nextVoice;
    private int _activeCount;
    private float _volume = 1f;
    private long _lastVoiceStart;

    public KeySoundMixer(int voiceCount = DefaultVoiceCount)
    {
        _voices = new Voice[Math.Max(1, voiceCount)];
    }

    /// <summary>Master volume 0…1.</summary>
    public float Volume
    {
        get => _volume;
        set => _volume = float.IsFinite(value) ? Math.Clamp(value, 0f, 1f) : 0f;
    }

    /// <summary>Stopwatch timestamp of the last Read that started a new voice (latency diagnostics).</summary>
    public long LastVoiceStartTimestamp => Interlocked.Read(ref _lastVoiceStart);

    public int ActiveVoices
    {
        get
        {
            lock (_lock) return _activeCount;
        }
    }

    /// <param name="pan">-1 (left) … 1 (right), equal-power with unity gain at the center.</param>
    public void Trigger(float[] samples, PlaybackVariation variation, float pan)
    {
        var angle = (Math.Clamp(pan, -1f, 1f) + 1f) * MathF.PI / 4f;
        var gain = variation.Gain * MathF.Sqrt(2f);
        lock (_lock)
        {
            ref var voice = ref _voices[_nextVoice];
            _nextVoice = (_nextVoice + 1) % _voices.Length;
            if (voice.Samples is null) _activeCount++;
            voice.Samples = samples;
            voice.Position = 0;
            voice.Rate = variation.Rate > 0 ? variation.Rate : 1f;
            voice.Left = gain * MathF.Cos(angle);
            voice.Right = gain * MathF.Sin(angle);
        }
    }

    public void StopAll()
    {
        lock (_lock)
        {
            for (var i = 0; i < _voices.Length; i++) _voices[i].Samples = null;
            _activeCount = 0;
        }
    }

    /// <summary>Fills <paramref name="stereo"/> (L,R,L,R…) with the mix; always writes every sample.</summary>
    public void Read(Span<float> stereo)
    {
        stereo.Clear();
        var frames = stereo.Length / 2;
        if (frames == 0) return;
        var volume = _volume;
        float peak = 0f;

        lock (_lock)
        {
            if (_activeCount == 0) return;

            for (var v = 0; v < _voices.Length; v++)
            {
                ref var voice = ref _voices[v];
                var samples = voice.Samples;
                if (samples is null) continue;

                var position = voice.Position;
                if (position == 0) Interlocked.Exchange(ref _lastVoiceStart, System.Diagnostics.Stopwatch.GetTimestamp());

                var rate = (double)voice.Rate;
                var leftGain = voice.Left * volume;
                var rightGain = voice.Right * volume;
                var sampleLength = samples.Length;

                for (var frame = 0; frame < frames; frame++)
                {
                    var index = (int)position;
                    if (index >= sampleLength)
                    {
                        samples = null;
                        break;
                    }
                    var fraction = (float)(position - index);
                    var s0 = samples[index];
                    var next = index + 1 < sampleLength ? samples[index + 1] : 0f;
                    var sample = s0 + (next - s0) * fraction;

                    var lIndex = frame * 2;
                    var lOut = stereo[lIndex] + sample * leftGain;
                    var rOut = stereo[lIndex + 1] + sample * rightGain;
                    stereo[lIndex] = lOut;
                    stereo[lIndex + 1] = rOut;

                    var lAbs = MathF.Abs(lOut);
                    if (lAbs > peak) peak = lAbs;
                    var rAbs = MathF.Abs(rOut);
                    if (rAbs > peak) peak = rAbs;

                    position += rate;
                }

                if (samples is not null && (int)position >= sampleLength) samples = null;
                if (samples is null) _activeCount--;
                voice.Samples = samples;
                voice.Position = position;
            }
        }

        if (peak > 1f)
        {
            for (var i = 0; i < stereo.Length; i++)
            {
                var s = stereo[i];
                if (s > 1f) stereo[i] = 1f;
                else if (s < -1f) stereo[i] = -1f;
            }
        }
    }
}
