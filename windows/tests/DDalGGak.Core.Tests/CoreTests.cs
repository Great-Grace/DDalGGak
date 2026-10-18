using System.Globalization;
using DDalGGak.Core;
using Xunit;

namespace DDalGGak.Core.Tests;

public class KeyTests
{
    [Theory]
    [InlineData(0x20, KeyCategory.Spacebar)]
    [InlineData(0x0D, KeyCategory.EnterBackspace)]
    [InlineData(0x08, KeyCategory.EnterBackspace)]
    [InlineData(0xA0, KeyCategory.Modifier)]
    [InlineData(0x5B, KeyCategory.Modifier)]
    [InlineData('A', KeyCategory.Standard)]
    [InlineData(0x70, KeyCategory.Standard)] // F1
    public void Categorizes_virtual_keys_like_the_mac_app(int vk, KeyCategory expected) =>
        Assert.Equal(expected, WindowsKeys.Category(vk));

    [Fact]
    public void Pans_left_hand_keys_left_and_right_hand_keys_right()
    {
        Assert.Equal(-0.22f, WindowsKeys.Pan('A'));
        Assert.Equal(0f, WindowsKeys.Pan(WindowsKeys.Space));
        Assert.Equal(0.22f, WindowsKeys.Pan(0x0D));
        Assert.Equal(0f, WindowsKeys.Pan(0x70));
    }

    [Fact]
    public void Repeat_filter_plays_only_the_first_key_down_until_key_up()
    {
        var filter = new KeyRepeatFilter();
        Assert.True(filter.KeyDown('A'));
        Assert.False(filter.KeyDown('A'));
        Assert.True(filter.KeyDown('B'));
        filter.KeyUp('A');
        Assert.True(filter.KeyDown('A'));
    }

    [Fact]
    public void Variation_stays_within_the_documented_swing()
    {
        Assert.Equal(PlaybackVariation.Neutral, PlaybackVariation.Make(0, 1, -1));
        var max = PlaybackVariation.Make(1, 1, 1);
        Assert.Equal(1.04f, max.Rate, 3);
        Assert.Equal(1.18f, max.Gain, 3);
        Assert.Equal(PlaybackVariation.Make(1, 1, 1), PlaybackVariation.Make(5, 9, 9));
        Assert.Equal(PlaybackVariation.Neutral, PlaybackVariation.Make(double.NaN, 1, 1));
    }
}

public class SoundTests
{
    private static string Sounds => Path.Combine(AppContext.BaseDirectory, "Sounds");

    [Fact]
    public void Loads_every_bundled_recording_at_the_output_rate()
    {
        var bank = SoundBank.Load(Sounds, 48_000, out var missing);
        Assert.Empty(missing);
        foreach (var profile in SoundProfiles.BuiltIn)
        {
            foreach (var category in Enum.GetValues<KeyCategory>())
            {
                var take = bank.Next(profile.Id, category);
                Assert.NotNull(take);
                Assert.True(take.Length > 1000);
                Assert.Contains(take, s => Math.Abs(s) > 0.01f);
            }
        }
    }

    [Fact]
    public void Standard_keys_rotate_through_six_distinct_takes()
    {
        var bank = SoundBank.Load(Sounds, 44_100, out _);
        var takes = Enumerable.Range(0, 12).Select(_ => bank.Next("blue", KeyCategory.Standard)!).ToList();
        Assert.Equal(6, takes.Take(6).Distinct().Count());
        Assert.Same(takes[0], takes[6]);
    }

    [Fact]
    public void Reports_missing_files_instead_of_throwing()
    {
        var bank = SoundBank.Load(Path.Combine(Path.GetTempPath(), "no-such-sounds"), 44_100, out var missing);
        Assert.Equal(4 * 9, missing.Count);
        Assert.Null(bank.Next("blue", KeyCategory.Standard));
    }

    [Fact]
    public void Resampling_keeps_duration()
    {
        var samples = Enumerable.Range(0, 441).Select(i => (float)i).ToArray();
        Assert.Equal(480, WavFile.Resample(samples, 44_100, 48_000).Length);
        Assert.Same(samples, WavFile.Resample(samples, 44_100, 44_100));
    }
}

public class MixerTests
{
    private static float[] Click(int length = 100) => Enumerable.Repeat(0.5f, length).ToArray();

    private static float[] Render(KeySoundMixer mixer, int frames)
    {
        var buffer = new float[frames * 2];
        mixer.Read(buffer);
        return buffer;
    }

    [Fact]
    public void Center_pan_plays_at_unity_on_both_channels()
    {
        var mixer = new KeySoundMixer();
        mixer.Trigger(Click(), PlaybackVariation.Neutral, 0);
        var output = Render(mixer, 10);
        Assert.Equal(0.5f, output[0], 3);
        Assert.Equal(0.5f, output[1], 3);
    }

    [Fact]
    public void Left_pan_is_louder_on_the_left()
    {
        var mixer = new KeySoundMixer();
        mixer.Trigger(Click(), PlaybackVariation.Neutral, -0.22f);
        var output = Render(mixer, 10);
        Assert.True(output[0] > output[1]);
    }

    [Fact]
    public void Voices_end_when_their_samples_run_out()
    {
        var mixer = new KeySoundMixer();
        mixer.Trigger(Click(50), PlaybackVariation.Neutral, 0);
        Render(mixer, 40);
        Assert.Equal(1, mixer.ActiveVoices);
        Render(mixer, 40);
        Assert.Equal(0, mixer.ActiveVoices);
        Assert.All(Render(mixer, 10), s => Assert.Equal(0f, s));
    }

    [Fact]
    public void Faster_rate_finishes_sooner_and_volume_scales_output()
    {
        var mixer = new KeySoundMixer { Volume = 0.5f };
        mixer.Trigger(Click(100), new PlaybackVariation(2f, 1f), 0);
        Assert.Equal(0.25f, Render(mixer, 10)[0], 3);
        Render(mixer, 40);
        Assert.Equal(0, mixer.ActiveVoices);
    }

    [Fact]
    public void Steals_the_oldest_voice_when_all_are_busy_and_clips_the_sum()
    {
        var mixer = new KeySoundMixer(voiceCount: 2);
        for (var i = 0; i < 3; i++) mixer.Trigger(Click(1000), new PlaybackVariation(1f, 4f), 0);
        Assert.Equal(2, mixer.ActiveVoices);
        Assert.All(Render(mixer, 10), s => Assert.Equal(1f, s));
    }
}

public class EngineTests
{
    private static (KeySoundEngine Engine, KeySoundMixer Mixer) Make()
    {
        var bank = SoundBank.Load(Path.Combine(AppContext.BaseDirectory, "Sounds"), 48_000, out _);
        var mixer = new KeySoundMixer();
        return (new KeySoundEngine(bank, mixer, new Random(1)), mixer);
    }

    [Fact]
    public void Plays_once_per_press_and_ignores_auto_repeat()
    {
        var (engine, mixer) = Make();
        Assert.True(engine.KeyDown('A'));
        Assert.False(engine.KeyDown('A'));
        engine.KeyUp('A');
        Assert.True(engine.KeyDown('A'));
        Assert.Equal(2, mixer.ActiveVoices);
    }

    [Fact]
    public void Disabling_silences_and_applies_volume()
    {
        var (engine, mixer) = Make();
        engine.Settings = new DDalGGakSettings { Volume = 0.3 };
        Assert.Equal(0.3f, mixer.Volume, 3);
        engine.KeyDown('A');
        engine.Settings = engine.Settings with { IsEnabled = false };
        Assert.Equal(0, mixer.ActiveVoices);
        Assert.False(engine.KeyDown('B'));
    }
}

public class SettingsTests
{
    private static string TempFile() => Path.Combine(Path.GetTempPath(), $"ddalggak-{Guid.NewGuid():N}", "settings.json");

    [Fact]
    public void Round_trips_and_clamps()
    {
        var store = new JsonSettingsStore(TempFile());
        Assert.Equal(new DDalGGakSettings(), store.Load());
        store.Save(new DDalGGakSettings { SelectedProfileId = "thock", IsEnabled = false, Volume = 3, VariationIntensity = -1 });
        var loaded = store.Load();
        Assert.Equal("thock", loaded.SelectedProfileId);
        Assert.False(loaded.IsEnabled);
        Assert.Equal(1, loaded.Volume);
        Assert.Equal(0, loaded.VariationIntensity);
    }

    [Fact]
    public void Unknown_profiles_and_corrupt_files_fall_back_to_defaults()
    {
        var path = TempFile();
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        File.WriteAllText(path, """{"selectedProfileId":"gone","volume":0.4}""");
        var loaded = new JsonSettingsStore(path).Load();
        Assert.Equal("blue", loaded.SelectedProfileId);
        Assert.Equal(0.4, loaded.Volume);
        Assert.Equal(DDalGGakSettings.DefaultVariationIntensity, loaded.VariationIntensity);

        File.WriteAllText(path, "{not json");
        Assert.Equal(new DDalGGakSettings(), new JsonSettingsStore(path).Load());
    }
}

public class StringsTests
{
    private static string Localizations => Path.Combine(AppContext.BaseDirectory, "Localizations");

    [Fact]
    public void Parses_comments_and_escapes()
    {
        var pairs = AppStrings.Parse("/* c */ \"a\" = \"x \\\"y\\\"\";\n// line\n\"b\"=\"1\\n2\";").ToList();
        Assert.Equal([("a", "x \"y\""), ("b", "1\n2")], pairs);
    }

    [Theory]
    [InlineData("ko-KR", "ko")]
    [InlineData("zh-CN", "zh-Hans")]
    [InlineData("zh-TW", "en")]
    [InlineData("ar-AE", "ar")]
    [InlineData("pt-BR", "en")]
    [InlineData("de-AT", "de")]
    public void Picks_the_translation_for_the_windows_display_language(string culture, string expected) =>
        Assert.Equal(expected, AppStrings.MatchLanguage(new CultureInfo(culture)));

    [Fact]
    public void Every_language_translates_the_shared_and_windows_tables()
    {
        var english = AppStrings.Load(Localizations, new CultureInfo("en-US"), "Localizable", "Windows");
        Assert.Equal("Keyboard sounds", english["Keyboard sounds"]);
        foreach (var culture in new[] { "ko-KR", "ja-JP", "zh-CN", "es-ES", "de-DE", "fr-FR", "hi-IN", "ar-SA" })
        {
            var strings = AppStrings.Load(Localizations, new CultureInfo(culture), "Localizable", "Windows");
            Assert.NotEqual("Keyboard sounds", strings["Keyboard sounds"]);
            Assert.NotEqual(english["Open DDalGGak"], strings["Open DDalGGak"]);
            Assert.Contains("42", strings.Format("Audio unavailable: %@", "42"));
        }
        Assert.True(AppStrings.Load(Localizations, new CultureInfo("ar-SA"), "Localizable").IsRightToLeft);
    }
}
