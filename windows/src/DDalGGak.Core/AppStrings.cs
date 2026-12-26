using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;

namespace DDalGGak.Core;

/// <summary>
/// Reads the Apple .strings tables in Localizations/&lt;lang&gt;.lproj that the macOS app also uses,
/// so both apps share one set of translations. Keys are the English text; a missing key shows itself.
/// </summary>
public sealed partial class AppStrings
{
    public static readonly string[] Languages = ["en", "ko", "ja", "zh-Hans", "es", "de", "fr", "hi", "ar"];

    private readonly Dictionary<string, string> _table;

    public string Language { get; }

    private AppStrings(string language, Dictionary<string, string> table)
    {
        Language = language;
        _table = table;
    }

    public bool IsRightToLeft => Language == "ar";

    public string this[string key] => _table.GetValueOrDefault(key, key);

    /// <summary>Formats a key containing %@ / %lld placeholders, filled in order.</summary>
    public string Format(string key, params object[] args)
    {
        var index = 0;
        return Placeholder().Replace(this[key], _ => index < args.Length
            ? Convert.ToString(args[index++], CultureInfo.CurrentCulture) ?? ""
            : "");
    }

    /// <summary>Loads the tables for the best language for <paramref name="culture"/>, falling back to English.</summary>
    public static AppStrings Load(string localizationsDirectory, CultureInfo culture, params string[] tables) =>
        Load(relative =>
        {
            var path = Path.Combine(localizationsDirectory, relative);
            return File.Exists(path) ? File.ReadAllText(path) : null;
        }, culture, tables);

    /// <param name="read">Returns the text of "&lt;lang&gt;.lproj/&lt;table&gt;.strings", or null when it does not exist.</param>
    public static AppStrings Load(Func<string, string?> read, CultureInfo culture, params string[] tables)
    {
        var language = MatchLanguage(culture);
        var table = new Dictionary<string, string>();
        foreach (var name in tables)
        {
            foreach (var lang in language == "en" ? ["en"] : new[] { "en", language })
            {
                var text = read($"{lang}.lproj/{name}.strings");
                if (text is null) continue;
                foreach (var (key, value) in Parse(text)) table[key] = value;
            }
        }
        return new AppStrings(language, table);
    }

    public static string MatchLanguage(CultureInfo culture)
    {
        for (var c = culture; !string.IsNullOrEmpty(c.Name); c = c.Parent)
        {
            if (c.Name.StartsWith("zh", StringComparison.OrdinalIgnoreCase))
            {
                // Only Simplified Chinese is translated; Traditional readers get English.
                return c.Name is "zh-Hans" or "zh-CN" or "zh-SG" or "zh" or "zh-Hans-CN" ? "zh-Hans" : "en";
            }
            var match = Languages.FirstOrDefault(l => string.Equals(l, c.Name, StringComparison.OrdinalIgnoreCase));
            if (match is not null) return match;
        }
        return "en";
    }

    /// <summary>Parses "key" = "value"; pairs, skipping /* */ and // comments; handles \" \\ \n \t escapes.</summary>
    public static IEnumerable<(string Key, string Value)> Parse(string text)
    {
        var i = 0;
        string? ReadQuoted()
        {
            SkipTrivia();
            if (i >= text.Length || text[i] != '"') return null;
            i++;
            var sb = new StringBuilder();
            while (i < text.Length && text[i] != '"')
            {
                if (text[i] == '\\' && i + 1 < text.Length)
                {
                    i++;
                    sb.Append(text[i] switch { 'n' => '\n', 't' => '\t', var c => c });
                }
                else sb.Append(text[i]);
                i++;
            }
            i++;
            return sb.ToString();
        }
        void SkipTrivia()
        {
            while (i < text.Length)
            {
                if (char.IsWhiteSpace(text[i])) i++;
                else if (text.AsSpan(i).StartsWith("/*"))
                {
                    var close = text.IndexOf("*/", i + 2, StringComparison.Ordinal);
                    i = close < 0 ? text.Length : close + 2;
                }
                else if (text.AsSpan(i).StartsWith("//"))
                {
                    var newline = text.IndexOf('\n', i);
                    i = newline < 0 ? text.Length : newline + 1;
                }
                else break;
            }
        }
        var pairs = new List<(string, string)>();
        while (true)
        {
            var key = ReadQuoted();
            if (key is null) break;
            SkipTrivia();
            if (i >= text.Length || text[i] != '=') throw new FormatException($"expected '=' after \"{key}\"");
            i++;
            var value = ReadQuoted() ?? throw new FormatException($"missing value for \"{key}\"");
            SkipTrivia();
            if (i < text.Length && text[i] == ';') i++;
            pairs.Add((key, value));
        }
        return pairs;
    }

    [GeneratedRegex("%(@|lld|d)")]
    private static partial Regex Placeholder();
}
