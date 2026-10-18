using System.IO;
using System.Reflection;

namespace DDalGGak.Windows;

/// <summary>
/// Recordings and translations embedded in the exe. Resource names come from MSBuild's RecursiveDir,
/// which uses '\' on Windows and '/' elsewhere, so lookups are normalized to '/'.
/// </summary>
public static class EmbeddedFiles
{
    private static readonly Assembly Assembly = typeof(EmbeddedFiles).Assembly;
    private static readonly Dictionary<string, string> Normalized =
        Assembly.GetManifestResourceNames().ToDictionary(n => n.Replace('\\', '/'), n => n, StringComparer.OrdinalIgnoreCase);

    public static IEnumerable<string> Names => Normalized.Keys;

    public static Stream? Open(string path) =>
        Normalized.TryGetValue(path, out var name) ? Assembly.GetManifestResourceStream(name) : null;

    public static string? ReadText(string path)
    {
        using var stream = Open(path);
        if (stream is null) return null;
        using var reader = new StreamReader(stream);
        return reader.ReadToEnd();
    }
}
