using DDalGGak.Core;
using NAudio.Wave;

namespace DDalGGak.Windows;

/// <summary>
/// WASAPI shared-mode output for the mixer. The mixer runs at the device's own mix rate (recordings are
/// resampled to it at load), which lets Windows use IAudioClient3 low-latency mode where available.
/// </summary>
public sealed class AudioOutput : IDisposable
{
    private const int LatencyMilliseconds = 20;

    private sealed class MixerProvider(KeySoundMixer mixer, int sampleRate) : ISampleProvider
    {
        public WaveFormat WaveFormat { get; } = WaveFormat.CreateIeeeFloatWaveFormat(sampleRate, 2);

        public int Read(Span<float> buffer)
        {
            mixer.Read(buffer);
            return buffer.Length;
        }
    }

    private readonly WasapiPlayer _player;

    /// <summary>The default device's shared-mode mix rate; load sounds at this rate.</summary>
    public int SampleRate { get; }

    public bool LowLatencyActive => _player.LowLatencyActive;

    private AudioOutput(WasapiPlayer player)
    {
        _player = player;
        SampleRate = player.DeviceMixFormat.SampleRate;
    }

    /// <summary>Opens the default output device. Throws when there is none.</summary>
    public static AudioOutput Open() => new(new WasapiPlayerBuilder()
        .WithSharedMode()
        .WithEventSync()
        .WithLowLatency(false)
        .WithLatency(LatencyMilliseconds)
        .WithMmcssThreadPriority("Pro Audio")
        .Build());

    public void Start(KeySoundMixer mixer)
    {
        _player.Init(new MixerProvider(mixer, SampleRate).ToWaveProvider());
        _player.Play();
    }

    public void Dispose()
    {
        _player.Stop();
        _player.Dispose();
    }
}
