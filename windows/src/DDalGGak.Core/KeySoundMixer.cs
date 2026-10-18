namespace DDalGGak.Core;

/// <summary>
/// Fixed pool of voices mixed into interleaved stereo float frames. The keyboard hook calls
/// <see cref="Trigger"/>; the audio thread calls <see cref="Read"/>. When every voice is busy the
/// oldest one is replaced, like the round-robin voice pool in AVAudioEngineKeySoundPlayer.
/// </summary>
public sealed class KeySoundMixer
{
    public const int DefaultVoiceCount = 24;

    private sealed class Voice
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
    private float _volume = 1f;
    private long _lastVoiceStart;

    public KeySoundMixer(int voiceCount = DefaultVoiceCount)
    {
        _voices = Enumerable.Range(0, voiceCount).Select(_ => new Voice()).ToArray();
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
            lock (_lock) return _voices.Count(v => v.Samples is not null);
        }
    }

    /// <param name="pan">-1 (left) … 1 (right), equal-power with unity gain at the center.</param>
    public void Trigger(float[] samples, PlaybackVariation variation, float pan)
    {
        var angle = (Math.Clamp(pan, -1f, 1f) + 1f) * MathF.PI / 4f;
        var gain = variation.Gain * MathF.Sqrt(2f);
        lock (_lock)
        {
            var voice = _voices[_nextVoice];
            _nextVoice = (_nextVoice + 1) % _voices.Length;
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
            foreach (var voice in _voices) voice.Samples = null;
        }
    }

    /// <summary>Fills <paramref name="stereo"/> (L,R,L,R…) with the mix; always writes every sample.</summary>
    public void Read(Span<float> stereo)
    {
        stereo.Clear();
        var frames = stereo.Length / 2;
        var volume = _volume;
        lock (_lock)
        {
            foreach (var voice in _voices)
            {
                var samples = voice.Samples;
                if (samples is null) continue;
                var position = voice.Position;
                if (position == 0) Interlocked.Exchange(ref _lastVoiceStart, System.Diagnostics.Stopwatch.GetTimestamp());
                for (var frame = 0; frame < frames; frame++)
                {
                    var index = (int)position;
                    if (index >= samples.Length)
                    {
                        samples = null;
                        break;
                    }
                    var fraction = (float)(position - index);
                    var next = index + 1 < samples.Length ? samples[index + 1] : 0f;
                    var sample = (samples[index] + (next - samples[index]) * fraction) * volume;
                    stereo[frame * 2] += sample * voice.Left;
                    stereo[frame * 2 + 1] += sample * voice.Right;
                    position += voice.Rate;
                }
                if (samples is not null && (int)position >= samples.Length) samples = null;
                voice.Samples = samples;
                voice.Position = position;
            }
        }
        for (var i = 0; i < stereo.Length; i++) stereo[i] = Math.Clamp(stereo[i], -1f, 1f);
    }
}
