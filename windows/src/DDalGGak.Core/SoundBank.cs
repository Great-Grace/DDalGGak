using System.Buffers.Binary;

namespace DDalGGak.Core;

public sealed record SoundProfile(string Id, string DisplayName, string Summary);

/// <summary>
/// The four recorded switches (same ids, names and summaries as SoundProfileCatalog.swift;
/// summaries are also the localization keys).
/// </summary>
public static class SoundProfiles
{
    public static readonly IReadOnlyList<SoundProfile> BuiltIn =
    [
        new("blue", "Kailh Box White", "Crisp click-bar snap with high-tactility mechanical precision."),
        new("brown", "Cherry MX Brown", "Subtle tactile bump with classic PBT housing acoustic resonance."),
        new("red", "Cherry MX Red", "Smooth linear switch with direct bottom-out clack."),
        new("thock", "NovelKeys Cream", "Deep marbly creamy thock with lubed mechanical switch acoustics."),
    ];

    public const string DefaultId = "blue";

    public static SoundProfile Resolve(string id) => BuiltIn.FirstOrDefault(p => p.Id == id) ?? BuiltIn[0];
}

/// <summary>
/// Decoded recordings per (switch, key category), resampled to the output rate at load time.
/// Standard keys rotate through six takes so repeated keystrokes don't sound identical.
/// </summary>
public sealed class SoundBank
{
    public const int StandardTakes = 6;
    private const int CategoryCount = 4;

    private readonly Dictionary<string, int> _profileIndices;
    private readonly float[][][][] _takes;
    private readonly int[][] _next;
    private string? _lastProfileId;
    private int _lastProfileIndex = -1;

    public int SampleRate { get; }

    private SoundBank(int sampleRate, Dictionary<string, int> profileIndices, float[][][][] takes)
    {
        SampleRate = sampleRate;
        _profileIndices = profileIndices;
        _takes = takes;
        _next = new int[takes.Length][];
        for (var i = 0; i < takes.Length; i++) _next[i] = new int[CategoryCount];
    }

    public static IEnumerable<string> FileNames(KeyCategory category) => category switch
    {
        KeyCategory.Standard => Enumerable.Range(1, StandardTakes).Select(i => $"standard_{i:00}.wav"),
        KeyCategory.Spacebar => ["spacebar.wav"],
        KeyCategory.EnterBackspace => ["enterBackspace.wav"],
        KeyCategory.Modifier => ["modifier.wav"],
        _ => throw new ArgumentOutOfRangeException(nameof(category)),
    };

    /// <summary>Loads Sounds/&lt;profile&gt;/*.wav from a directory. Returns the files that were missing or unreadable.</summary>
    public static SoundBank Load(string soundsDirectory, int outputSampleRate, out List<string> missing) =>
        Load(relative => File.Exists(Path.Combine(soundsDirectory, relative)) ? File.OpenRead(Path.Combine(soundsDirectory, relative)) : null,
            outputSampleRate, out missing);

    /// <param name="open">Opens "&lt;profile&gt;/&lt;file&gt;.wav", or returns null when it does not exist.</param>
    public static SoundBank Load(Func<string, Stream?> open, int outputSampleRate, out List<string> missing)
    {
        var profiles = SoundProfiles.BuiltIn;
        var profileIndices = new Dictionary<string, int>(profiles.Count);
        var allTakes = new float[profiles.Count][][][];
        missing = [];

        for (var p = 0; p < profiles.Count; p++)
        {
            var profile = profiles[p];
            profileIndices[profile.Id] = p;
            var categoryTakes = new float[CategoryCount][][];

            foreach (var category in Enum.GetValues<KeyCategory>())
            {
                var takes = new List<float[]>();
                foreach (var name in FileNames(category))
                {
                    var relative = $"{profile.Id}/{name}";
                    try
                    {
                        using var stream = open(relative) ?? throw new FileNotFoundException(relative);
                        var wav = WavFile.Read(stream);
                        takes.Add(WavFile.Resample(wav.Samples, wav.SampleRate, outputSampleRate));
                    }
                    catch (Exception e) when (e is IOException or InvalidDataException or UnauthorizedAccessException)
                    {
                        missing.Add($"{profile.Id}/{name}");
                    }
                }
                if (takes.Count > 0) categoryTakes[(int)category] = [.. takes];
            }

            allTakes[p] = categoryTakes;
        }

        return new SoundBank(outputSampleRate, profileIndices, allTakes);
    }

    /// <summary>Next take for the key, falling back to the standard takes; null if nothing loaded.</summary>
    public float[]? Next(string profileId, KeyCategory category)
    {
        int pIdx;
        if (profileId == _lastProfileId)
        {
            pIdx = _lastProfileIndex;
        }
        else if (_profileIndices.TryGetValue(profileId, out pIdx))
        {
            _lastProfileId = profileId;
            _lastProfileIndex = pIdx;
        }
        else
        {
            return null;
        }

        var catIdx = (int)category;
        var takes = _takes[pIdx][catIdx];
        if (takes is null || takes.Length == 0)
        {
            catIdx = (int)KeyCategory.Standard;
            takes = _takes[pIdx][catIdx];
            if (takes is null || takes.Length == 0) return null;
        }

        var cursors = _next[pIdx];
        var index = cursors[catIdx];
        cursors[catIdx] = (index + 1) % takes.Length;
        return takes[index];
    }
}

/// <summary>Minimal RIFF/WAVE reader for the bundled 16-bit PCM recordings (mono or stereo → mono).</summary>
public static class WavFile
{
    public readonly record struct Decoded(float[] Samples, int SampleRate);

    public static Decoded Read(Stream stream)
    {
        using var reader = new BinaryReader(stream, System.Text.Encoding.ASCII, leaveOpen: true);
        if (new string(reader.ReadChars(4)) != "RIFF") throw new InvalidDataException("not RIFF");
        reader.ReadInt32();
        if (new string(reader.ReadChars(4)) != "WAVE") throw new InvalidDataException("not WAVE");

        int channels = 0, sampleRate = 0, bits = 0;
        while (reader.BaseStream.Position + 8 <= reader.BaseStream.Length)
        {
            var id = new string(reader.ReadChars(4));
            var size = reader.ReadInt32();
            var next = reader.BaseStream.Position + size + (size & 1);
            if (id == "fmt ")
            {
                var format = reader.ReadInt16();
                channels = reader.ReadInt16();
                sampleRate = reader.ReadInt32();
                reader.ReadInt32();
                reader.ReadInt16();
                bits = reader.ReadInt16();
                if (format != 1 || bits != 16 || channels is < 1 or > 2)
                    throw new InvalidDataException($"unsupported WAV (format {format}, {bits}-bit, {channels} ch)");
            }
            else if (id == "data")
            {
                if (channels == 0) throw new InvalidDataException("data before fmt");
                var raw = reader.ReadBytes(size);
                var frameStride = 2 * channels;
                var frames = raw.Length / frameStride;
                var samples = new float[frames];
                var span = raw.AsSpan();
                const float invScale = 1f / 32768f;

                if (channels == 1)
                {
                    for (var i = 0; i < frames; i++)
                    {
                        samples[i] = BinaryPrimitives.ReadInt16LittleEndian(span.Slice(i * 2, 2)) * invScale;
                    }
                }
                else
                {
                    for (var i = 0; i < frames; i++)
                    {
                        var offset = i * 4;
                        var l = BinaryPrimitives.ReadInt16LittleEndian(span.Slice(offset, 2));
                        var r = BinaryPrimitives.ReadInt16LittleEndian(span.Slice(offset + 2, 2));
                        samples[i] = (l + r) * (invScale * 0.5f);
                    }
                }
                return new Decoded(samples, sampleRate);
            }
            reader.BaseStream.Position = next;
        }
        throw new InvalidDataException("no data chunk");
    }

    /// <summary>Linear-interpolation resample; plenty for short percussive clips.</summary>
    public static float[] Resample(float[] samples, int fromRate, int toRate)
    {
        if (fromRate == toRate || samples.Length == 0) return samples;
        var length = (int)Math.Max(1, (long)samples.Length * toRate / fromRate);
        var result = new float[length];
        var step = (double)fromRate / toRate;
        for (var i = 0; i < length; i++)
        {
            var position = i * step;
            var index = (int)position;
            var fraction = (float)(position - index);
            var a = samples[Math.Min(index, samples.Length - 1)];
            var b = samples[Math.Min(index + 1, samples.Length - 1)];
            result[i] = a + (b - a) * fraction;
        }
        return result;
    }
}
