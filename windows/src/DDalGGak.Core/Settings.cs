using System.Text.Json;
using System.Text.Json.Serialization;

namespace DDalGGak.Core;

/// <summary>Same fields and defaults as DDalGGakSettings.swift; values are clamped to 0…1.</summary>
public sealed record DDalGGakSettings
{
    public const double DefaultVariationIntensity = 0.5;
    public const double DefaultVolume = 0.8;

    public string SelectedProfileId { get; init; } = SoundProfiles.DefaultId;
    public bool IsEnabled { get; init; } = true;

    public double VariationIntensity
    {
        get;
        init => field = Clamp(value);
    } = DefaultVariationIntensity;

    public double Volume
    {
        get;
        init => field = Clamp(value);
    } = DefaultVolume;

    private static double Clamp(double value) => double.IsFinite(value) ? Math.Clamp(value, 0, 1) : 0;
}

/// <summary>JSON file store (%APPDATA%\DDalGGak\settings.json in the app). Unreadable files load defaults.</summary>
public sealed class JsonSettingsStore(string path)
{
    private static readonly JsonSerializerOptions Options = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        WriteIndented = true,
        NumberHandling = JsonNumberHandling.AllowNamedFloatingPointLiterals,
    };

    public string Path { get; } = path;

    public DDalGGakSettings Load()
    {
        try
        {
            if (!File.Exists(Path)) return new DDalGGakSettings();
            var settings = JsonSerializer.Deserialize<DDalGGakSettings>(File.ReadAllText(Path), Options);
            return settings is null ? new DDalGGakSettings() : settings with
            {
                SelectedProfileId = SoundProfiles.Resolve(settings.SelectedProfileId ?? SoundProfiles.DefaultId).Id,
            };
        }
        catch (Exception e) when (e is IOException or JsonException or UnauthorizedAccessException)
        {
            return new DDalGGakSettings();
        }
    }

    public void Save(DDalGGakSettings settings)
    {
        Directory.CreateDirectory(System.IO.Path.GetDirectoryName(Path)!);
        var temp = Path + ".tmp";
        File.WriteAllText(temp, JsonSerializer.Serialize(settings, Options));
        File.Move(temp, Path, overwrite: true);
    }
}
