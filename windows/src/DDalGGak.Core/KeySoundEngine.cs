namespace DDalGGak.Core;

/// <summary>
/// Turns key events into voices: filters auto-repeat, picks the next take for the key category,
/// applies the variation and stereo position, and honours the enabled/volume settings.
/// Key events must arrive on one thread (the hook thread).
/// </summary>
public sealed class KeySoundEngine(SoundBank bank, KeySoundMixer mixer, Random? random = null)
{
    private readonly KeyRepeatFilter _filter = new();
    private readonly Random _random = random ?? new Random();
    private DDalGGakSettings _settings = new();

    public DDalGGakSettings Settings
    {
        get => _settings;
        set
        {
            _settings = value;
            mixer.Volume = (float)value.Volume;
            if (!value.IsEnabled)
            {
                _filter.Reset();
                mixer.StopAll();
            }
        }
    }

    /// <returns>True when a sound was triggered.</returns>
    public bool KeyDown(int virtualKey)
    {
        if (!_filter.KeyDown(virtualKey) || !_settings.IsEnabled) return false;
        var samples = bank.Next(_settings.SelectedProfileId, WindowsKeys.Category(virtualKey));
        if (samples is null) return false;
        mixer.Trigger(samples, PlaybackVariation.Random(_settings.VariationIntensity, _random), WindowsKeys.Pan(virtualKey));
        return true;
    }

    public void KeyUp(int virtualKey) => _filter.KeyUp(virtualKey);
}
