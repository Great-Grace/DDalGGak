using System.Globalization;
using System.IO;
using System.Windows;
using System.Windows.Threading;
using DDalGGak.Core;
using Forms = System.Windows.Forms;

namespace DDalGGak.Windows;

/// <summary>
/// Composition root: loads recordings and translations, starts audio and the keyboard hook,
/// and lives in the notification area. Closing the window keeps sounds running.
/// </summary>
public partial class App : System.Windows.Application
{
    private const int FallbackSampleRate = 48_000;

    private Mutex? _singleInstance;
    private KeyboardHook? _hook;
    private AudioOutput? _audio;
    private Forms.NotifyIcon? _tray;
    private Forms.ToolStripMenuItem? _toggleItem;
    private MainWindow? _window;
    private DispatcherTimer? _saveTimer;
    private bool _hintShown;

    public AppStrings Strings { get; private set; } = null!;
    public KeySoundEngine Engine { get; private set; } = null!;
    public JsonSettingsStore Store { get; private set; } = null!;
    public string Status { get; private set; } = "";

    public event Action? StateChanged;

    /// <summary>Hook events received and sounds triggered since start (read by --selftest).</summary>
    public int HookEvents { get; private set; }
    public int TriggeredKeys { get; private set; }
    public bool AudioRunning => _audio is not null;
    public string AudioDescription => _audio?.Describe() ?? "none";
    public long LastHookTimestamp { get; private set; }
    public KeySoundMixer Mixer { get; private set; } = null!;

    private static string? ArgValue(string[] args, string name)
    {
        var index = Array.FindIndex(args, a => a.Equals(name, StringComparison.OrdinalIgnoreCase));
        return index >= 0 && index + 1 < args.Length ? args[index + 1] : null;
    }

    protected override void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);
        if (e.Args.Contains("--smoke", StringComparer.OrdinalIgnoreCase))
        {
            var reportPath = ArgValue(e.Args, "--smoke-report");
            using var report = reportPath is not null ? new StreamWriter(reportPath) : StreamWriter.Null;
            Shutdown(SmokeTest(report));
            return;
        }
        _singleInstance = new Mutex(initiallyOwned: true, @"Local\DDalGGak.SingleInstance", out var isFirst);
        if (!isFirst)
        {
            Shutdown();
            return;
        }

        // --lang xx forces a UI language (used by --selftest screenshots); otherwise the Windows display language.
        var language = ArgValue(e.Args, "--lang");
        Strings = AppStrings.Load(ReadTranslation, language is null ? CultureInfo.CurrentUICulture : new CultureInfo(language),
            "Localizable", "Windows");
        var selfTestDirectory = ArgValue(e.Args, "--selftest");

        Exception? audioError = null;
        try
        {
            _audio = AudioOutput.Open();
        }
        catch (Exception error)
        {
            audioError = error;
        }
        var sampleRate = _audio?.SampleRate ?? FallbackSampleRate;

        var bank = SoundBank.Load(name => EmbeddedFiles.Open($"Sounds/{name}"), sampleRate, out var missing);
        var mixer = Mixer = new KeySoundMixer();
        Engine = new KeySoundEngine(bank, mixer);
        Store = new JsonSettingsStore(selfTestDirectory is not null
            ? Path.Combine(selfTestDirectory, "settings.json") // never touch the user's real settings
            : Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "DDalGGak", "settings.json"));
        Engine.Settings = Store.Load();

        try
        {
            if (audioError is not null) throw audioError;
            _audio!.Start(mixer);
            Status = missing.Count == 0
                ? Strings[Engine.Settings.IsEnabled ? "Listening" : "Paused"]
                : Strings.Format("Audio unavailable: %@", string.Join(", ", missing));
        }
        catch (Exception error)
        {
            _audio?.Dispose();
            _audio = null;
            Status = Strings.Format("Audio unavailable: %@", error.Message);
        }

        _hook = new KeyboardHook();
        _hook.KeyDown += vk =>
        {
            HookEvents++;
            LastHookTimestamp = System.Diagnostics.Stopwatch.GetTimestamp();
            if (Engine.KeyDown(vk)) TriggeredKeys++;
        };
        _hook.KeyUp += vk => Engine.KeyUp(vk);

        CreateTray();
        if (selfTestDirectory is not null)
        {
            ShowWindow();
            Dispatcher.InvokeAsync(async () => Quit(await SelfTest.RunAsync(this, _window!, selfTestDirectory)));
        }
        else if (!e.Args.Contains("--background", StringComparer.OrdinalIgnoreCase))
        {
            ShowWindow();
        }
    }

    /// <summary>Translation tables are embedded under Localizations/ (same layout as the repo folder).</summary>
    private static string? ReadTranslation(string path) => EmbeddedFiles.ReadText($"Localizations/{path}");

    public void UpdateSettings(Func<DDalGGakSettings, DDalGGakSettings> change, bool deferSave = false)
    {
        Engine.Settings = change(Engine.Settings);
        if (deferSave)
        {
            ScheduleDeferredSave();
        }
        else
        {
            FlushSettings();
        }
        if (_toggleItem is not null) _toggleItem.Text = Strings[Engine.Settings.IsEnabled ? "Pause" : "Listen"];
        StateChanged?.Invoke();
    }

    private void ScheduleDeferredSave()
    {
        _saveTimer ??= new DispatcherTimer(TimeSpan.FromMilliseconds(250), DispatcherPriority.Background, (_, _) =>
        {
            _saveTimer?.Stop();
            FlushSettings();
        }, Dispatcher);
        _saveTimer.Stop();
        _saveTimer.Start();
    }

    private void FlushSettings()
    {
        _saveTimer?.Stop();
        try
        {
            Store.Save(Engine.Settings);
            if (_audio is not null) Status = Strings[Engine.Settings.IsEnabled ? "Listening" : "Paused"];
        }
        catch (Exception error) when (error is IOException or UnauthorizedAccessException)
        {
            Status = Strings.Format("Unable to save settings: %@", error.Message);
        }
    }

    public void ShowWindow()
    {
        _window ??= new MainWindow();
        _window.Show();
        if (_window.WindowState == WindowState.Minimized) _window.WindowState = WindowState.Normal;
        _window.Activate();
    }

    /// <summary>Called when the window is closed with ✕: hide it and say once where the app went.</summary>
    public void HideToTray()
    {
        _window?.Hide();
        if (_hintShown || _tray is null) return;
        _hintShown = true;
        _tray.ShowBalloonTip(4000, "DDalGGak",
            Strings["DDalGGak keeps running in the notification area. Right-click the tray icon to quit."],
            Forms.ToolTipIcon.None);
    }

    public void Quit(int exitCode = 0)
    {
        if (_saveTimer?.IsEnabled == true) FlushSettings();
        _hook?.Dispose();
        _audio?.Dispose();
        if (_tray is not null)
        {
            _tray.Visible = false;
            _tray.Dispose();
        }
        _singleInstance?.ReleaseMutex();
        Shutdown(exitCode);
    }

    /// <summary>
    /// CI check of the packaged exe without audio hardware or a hook: every embedded recording decodes
    /// and mixes (exit 5 otherwise, like the macOS --smoke), every language has its translations (exit 6).
    /// </summary>
    private static int SmokeTest(TextWriter report)
    {
        report.WriteLine($"resources: {string.Join(", ", EmbeddedFiles.Names)}");
        var bank = SoundBank.Load(name => EmbeddedFiles.Open($"Sounds/{name}"), FallbackSampleRate, out var missing);
        var mixer = new KeySoundMixer();
        var engine = new KeySoundEngine(bank, mixer);
        var buffer = new float[2048];
        var audible = engine.KeyDown('A') && engine.KeyDown(WindowsKeys.Space);
        mixer.Read(buffer);
        report.WriteLine($"sounds: missing={missing.Count} audible={audible} peak={buffer.Max(Math.Abs)}");
        if (missing.Count > 0 || !audible || buffer.All(s => s == 0)) return 5;

        var failed = false;
        foreach (var language in AppStrings.Languages.Where(l => l != "en"))
        {
            var strings = AppStrings.Load(ReadTranslation, new CultureInfo(language), "Localizable", "Windows");
            var ok = strings.Language == language && strings["Open DDalGGak"] != "Open DDalGGak";
            report.WriteLine($"strings {language}: matched={strings.Language} open={strings["Open DDalGGak"]} volume={strings["Keyboard sounds"]} ok={ok}");
            failed |= !ok;
        }
        return failed ? 6 : 0;
    }

    private void CreateTray()
    {
        using var iconStream = GetResourceStream(new Uri("pack://application:,,,/Assets/DDalGGak.ico")).Stream;
        var menu = new Forms.ContextMenuStrip { RightToLeft = Strings.IsRightToLeft ? Forms.RightToLeft.Yes : Forms.RightToLeft.No };
        menu.Items.Add(Strings["Open DDalGGak"], null, (_, _) => ShowWindow());
        _toggleItem = new Forms.ToolStripMenuItem(Strings[Engine.Settings.IsEnabled ? "Pause" : "Listen"], null,
            (_, _) => UpdateSettings(s => s with { IsEnabled = !s.IsEnabled }));
        menu.Items.Add(_toggleItem);
        menu.Items.Add(new Forms.ToolStripSeparator());
        menu.Items.Add(Strings["Quit DDalGGak"], null, (_, _) => Quit());

        _tray = new Forms.NotifyIcon
        {
            Icon = new System.Drawing.Icon(iconStream),
            Text = "DDalGGak",
            ContextMenuStrip = menu,
            Visible = true,
        };
        _tray.MouseClick += (_, args) =>
        {
            if (args.Button == Forms.MouseButtons.Left) ShowWindow();
        };
    }
}
