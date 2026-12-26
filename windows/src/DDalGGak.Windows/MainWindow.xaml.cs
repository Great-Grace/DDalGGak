using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Controls;
using System.Windows.Interop;
using System.Windows.Media;
using Color = System.Windows.Media.Color;
using DDalGGak.Core;

namespace DDalGGak.Windows;

public partial class MainWindow : Window
{
    private static readonly Dictionary<string, SolidColorBrush> AccentBrushes = CreateAccentBrushes();
    private static readonly SolidColorBrush FallbackBrush = CreateFrozenBrush(Colors.White);

    private static Dictionary<string, SolidColorBrush> CreateAccentBrushes() => new()
    {
        ["blue"] = CreateFrozenBrush(Color.FromRgb(77, 173, 255)),
        ["brown"] = CreateFrozenBrush(Color.FromRgb(214, 138, 77)),
        ["red"] = CreateFrozenBrush(Color.FromRgb(255, 84, 94)),
        ["thock"] = CreateFrozenBrush(Color.FromRgb(143, 235, 168)),
    };

    private static SolidColorBrush CreateFrozenBrush(Color color)
    {
        var brush = new SolidColorBrush(color);
        brush.Freeze();
        return brush;
    }

    private readonly App _app = (App)System.Windows.Application.Current;
    private bool _updating;

    public MainWindow()
    {
        InitializeComponent();
        var strings = _app.Strings;
        FlowDirection = strings.IsRightToLeft ? FlowDirection.RightToLeft : FlowDirection.LeftToRight;

        SoundLabel.Text = strings["Sound"];
        VolumeLabel.Text = strings["Volume"];
        VariationLabel.Text = strings["Variation"];
        UniformLabel.Text = strings["Uniform"];
        OrganicLabel.Text = strings["Organic"];
        AutomationProperties.SetName(EnabledToggle, strings["Keyboard sounds"]);
        AutomationProperties.SetName(VolumeSlider, strings["Volume"]);
        AutomationProperties.SetName(VariationSlider, strings["Variation"]);
        AutomationProperties.SetName(QuitButton, strings["Quit DDalGGak"]);
        QuitButton.ToolTip = strings["Quit DDalGGak"];
        VariationSlider.ToolTip = strings["Adds a slight random pitch and level change to every keystroke"];

        foreach (var profile in SoundProfiles.BuiltIn)
        {
            var row = new RadioButton
            {
                Style = (Style)FindResource("SwitchRow"),
                GroupName = "Switch",
                Tag = AccentBrushes[profile.Id],
                Content = new StackPanel
                {
                    Children =
                    {
                        new TextBlock { Text = profile.DisplayName, FontSize = 14, FontWeight = FontWeights.Bold, Foreground = (Brush)FindResource("PrimaryText"), FlowDirection = FlowDirection.LeftToRight, HorizontalAlignment = HorizontalAlignment.Left },
                        new TextBlock { Text = strings[profile.Summary], FontSize = 11, Foreground = (Brush)FindResource("SecondaryText"), TextWrapping = TextWrapping.Wrap, Margin = new Thickness(0, 2, 0, 0) },
                    },
                },
            };
            AutomationProperties.SetName(row, strings.Format("Select %@", profile.DisplayName));
            row.Checked += (_, _) =>
            {
                if (!_updating) _app.UpdateSettings(s => s with { SelectedProfileId = profile.Id });
            };
            row.DataContext = profile.Id;
            ProfileList.Children.Add(row);
        }

        _app.StateChanged += Render;
        Render();
    }

    private void Render()
    {
        _updating = true;
        var settings = _app.Engine.Settings;
        var strings = _app.Strings;
        var accent = AccentBrushes.GetValueOrDefault(settings.SelectedProfileId, FallbackBrush);

        SelectedName.Text = SoundProfiles.Resolve(settings.SelectedProfileId).DisplayName;
        EnabledToggle.IsChecked = settings.IsEnabled;
        foreach (RadioButton row in ProfileList.Children) row.IsChecked = (string)row.DataContext == settings.SelectedProfileId;
        VolumeSlider.Value = settings.Volume;
        VariationSlider.Value = settings.VariationIntensity;
        VolumeValue.Text = $"{Math.Round(settings.Volume * 100)}%";
        VariationValue.Text = $"{Math.Round(settings.VariationIntensity * 100)}%";
        VolumeValue.Foreground = VariationValue.Foreground = accent;

        ListenButton.Content = strings[settings.IsEnabled ? "Pause" : "Listen"];
        ListenButton.ToolTip = strings[settings.IsEnabled ? "Pause key sounds" : "Start listening and play key sounds"];
        ListenButton.Background = accent;
        EnabledToggle.Background = accent;
        StatusDot.Fill = settings.IsEnabled ? accent : (Brush)FindResource("Disabled");
        StatusText.Text = _app.Status;
        AutomationProperties.SetName(StatusText, $"{strings["Status"]}: {_app.Status}");
        _updating = false;
    }

    private void OnEnabledClick(object sender, RoutedEventArgs e) =>
        _app.UpdateSettings(s => s with { IsEnabled = EnabledToggle.IsChecked == true });

    private void OnListenClick(object sender, RoutedEventArgs e) =>
        _app.UpdateSettings(s => s with { IsEnabled = !s.IsEnabled });

    private void OnQuitClick(object sender, RoutedEventArgs e) => _app.Quit();

    private void OnVolumeChanged(object sender, RoutedPropertyChangedEventArgs<double> e)
    {
        if (!_updating) _app.UpdateSettings(s => s with { Volume = e.NewValue }, deferSave: true);
    }

    private void OnVariationChanged(object sender, RoutedPropertyChangedEventArgs<double> e)
    {
        if (!_updating) _app.UpdateSettings(s => s with { VariationIntensity = e.NewValue }, deferSave: true);
    }

    protected override void OnClosing(CancelEventArgs e)
    {
        // ✕ hides to the tray; Quit (button or tray menu) exits.
        e.Cancel = true;
        _app.HideToTray();
    }

    protected override void OnSourceInitialized(EventArgs e)
    {
        base.OnSourceInitialized(e);
        // Dark title bar to match the panel (Windows 10 20H1+ / 11); ignored where unsupported.
        var enabled = 1;
        DwmSetWindowAttribute(new WindowInteropHelper(this).Handle, 20, ref enabled, sizeof(int));
    }

    [DllImport("dwmapi.dll")]
    private static extern int DwmSetWindowAttribute(IntPtr hwnd, int attribute, ref int value, int size);
}
