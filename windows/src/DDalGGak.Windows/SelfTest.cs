using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Interop;
using NAudio.Wave;

namespace DDalGGak.Windows;

/// <summary>
/// End-to-end check of the real exe for CI (`--selftest &lt;dir&gt;`): renders the window to PNG, injects
/// keystrokes with SendInput to prove the global hook triggers sounds (and filters auto-repeat), and,
/// when an output device exists, records the app's own output in loopback to measure
/// keystroke-to-audio latency. Writes report.txt to the directory.
/// </summary>
internal static partial class SelfTest
{
    public const int HookFailed = 7;
    public const int ScreenshotFailed = 8;
    public const int AudioSilent = 9;

    public static async Task<int> RunAsync(App app, MainWindow window, string directory)
    {
        Directory.CreateDirectory(directory);
        await using var report = new StreamWriter(Path.Combine(directory, "report.txt"), append: true);
        await report.WriteLineAsync($"language={app.Strings.Language} rtl={app.Strings.IsRightToLeft} status={app.Status}");
        await report.WriteLineAsync($"output: {app.AudioDescription}");
        var result = 0;

        // 1. Window render.
        await Task.Delay(800);
        var png = Path.Combine(directory, $"window-{app.Strings.Language}.png");
        try
        {
            SaveWindow(window, png);
            await report.WriteLineAsync($"screenshot={Path.GetFileName(png)} size={window.ActualWidth}x{window.ActualHeight}");
        }
        catch (Exception error)
        {
            await report.WriteLineAsync($"screenshot failed: {error.Message}");
            result = ScreenshotFailed;
        }

        // Hide the window so injected Space/letters can't press its buttons; the hook is global.
        window.Hide();
        await Task.Delay(200);

        // 2. Hook: A pressed with two auto-repeats, B, Space → exactly three sounds.
        var before = app.TriggeredKeys;
        Send(Key('A', down: true), Key('A', down: true), Key('A', down: true), Key('A', down: false));
        Send(Key('B', down: true), Key('B', down: false));
        Send(Key(0x20, down: true), Key(0x20, down: false));
        await Task.Delay(500);
        var triggered = app.TriggeredKeys - before;
        await report.WriteLineAsync($"hook: injected=3 presses (+2 repeats) triggered={triggered} seen={app.HookEvents}");
        if (triggered != 3) result = HookFailed;

        // 3. Audio: loopback-record our own output and time the first audible packet after a keystroke.
        if (!app.AudioRunning)
        {
            await report.WriteLineAsync("audio: no output device (skipped)");
        }
        else
        {
            var latencies = await MeasureLatencyAsync(app, report);
            if (latencies.Count == 0)
            {
                await report.WriteLineAsync("audio: no sound captured after keystrokes");
                result = result == 0 ? AudioSilent : result;
            }
            else
            {
                latencies.Sort();
                await report.WriteLineAsync(
                    $"audio: keystroke→engine latency ms min={latencies[0]:F1} median={latencies[latencies.Count / 2]:F1} max={latencies[^1]:F1} n={latencies.Count}");
            }
        }

        // Same measure as the macOS figure on the site: the process's own memory after use.
        using (var process = Process.GetCurrentProcess())
        {
            process.Refresh();
            await report.WriteLineAsync(
                $"memory: workingSetMB={process.WorkingSet64 / 1048576.0:F1} privateMB={process.PrivateMemorySize64 / 1048576.0:F1} managedMB={GC.GetTotalMemory(false) / 1048576.0:F1}");
        }
        await report.WriteLineAsync($"result={result}");
        return result;
    }

    private static async Task<List<double>> MeasureLatencyAsync(App app, TextWriter report)
    {
        var latencies = new List<double>();
        var hookMs = new List<double>();
        var renderMs = new List<double>();
        var engineMs = new List<double>();
        using var recorder = new WasapiRecorderBuilder().WithLoopbackCapture().Build();
        var format = recorder.WaveFormat;
        await report.WriteLineAsync($"loopback format: {format.Encoding} {format.SampleRate}Hz {format.Channels}ch {format.BitsPerSample}bit");

        long sentAt = 0; // 100-ns QPC units, same clock as the capture packets
        long firstLoud = 0;
        recorder.DataAvailable += (buffer, flags, devicePosition, qpcPosition) =>
        {
            var armed = Interlocked.Read(ref sentAt);
            if (armed == 0 || Interlocked.Read(ref firstLoud) != 0) return;
            var frame = FirstLoudFrame(buffer, format);
            if (frame < 0) return;
            Interlocked.Exchange(ref firstLoud, qpcPosition + frame * 10_000_000L / format.SampleRate);
        };
        recorder.StartRecording();
        await Task.Delay(300);

        foreach (var key in new[] { 'J', 'K', 'L', 'F', 'D', 'S', 'G', 'H' })
        {
            Interlocked.Exchange(ref firstLoud, 0);
            Interlocked.Exchange(ref sentAt, QpcNow());
            Send(Key(key, down: true));
            await Task.Delay(250);
            Send(Key(key, down: false));
            var loud = Interlocked.Read(ref firstLoud);
            var sent = Interlocked.Read(ref sentAt);
            var hook = ToQpc100ns(app.LastHookTimestamp);
            var rendered = ToQpc100ns(app.Mixer.LastVoiceStartTimestamp);
            if (loud != 0)
            {
                latencies.Add((loud - sent) / 10_000.0);
                hookMs.Add((hook - sent) / 10_000.0);
                renderMs.Add((rendered - hook) / 10_000.0);
                engineMs.Add((loud - rendered) / 10_000.0);
            }
            Interlocked.Exchange(ref sentAt, 0);
            await Task.Delay(250);
        }
        recorder.StopRecording();
        static string Median(List<double> values) => values.Count == 0 ? "-" : values.Order().ElementAt(values.Count / 2).ToString("F1");
        await report.WriteLineAsync($"audio stages ms (median): input→hook={Median(hookMs)} hook→mixer={Median(renderMs)} mixer→engine={Median(engineMs)}");
        return latencies;
    }

    private static int FirstLoudFrame(ReadOnlySpan<byte> buffer, WaveFormat format)
    {
        const float threshold = 0.01f;
        if (format.Encoding == WaveFormatEncoding.IeeeFloat || (format.Encoding == WaveFormatEncoding.Extensible && format.BitsPerSample == 32))
        {
            var samples = MemoryMarshal.Cast<byte, float>(buffer);
            for (var i = 0; i < samples.Length; i++)
                if (Math.Abs(samples[i]) > threshold) return i / format.Channels;
        }
        else if (format.BitsPerSample == 16)
        {
            var samples = MemoryMarshal.Cast<byte, short>(buffer);
            for (var i = 0; i < samples.Length; i++)
                if (Math.Abs(samples[i] / 32768f) > threshold) return i / format.Channels;
        }
        return -1;
    }

    private static long QpcNow() => ToQpc100ns(Stopwatch.GetTimestamp());

    private static long ToQpc100ns(long stopwatchTimestamp) => (long)(stopwatchTimestamp * (10_000_000.0 / Stopwatch.Frequency));

    /// <summary>Copies the window's real on-screen pixels (title bar, DPI scaling and RTL included).</summary>
    private static void SaveWindow(Window window, string path)
    {
        window.Activate();
        if (!GetWindowRect(new WindowInteropHelper(window).Handle, out var rect))
            throw new InvalidOperationException($"GetWindowRect failed ({Marshal.GetLastPInvokeError()})");
        var width = rect.Right - rect.Left;
        var height = rect.Bottom - rect.Top;
        using var bitmap = new System.Drawing.Bitmap(width, height);
        using (var graphics = System.Drawing.Graphics.FromImage(bitmap))
        {
            graphics.CopyFromScreen(rect.Left, rect.Top, 0, 0, new System.Drawing.Size(width, height));
        }
        bitmap.Save(path, System.Drawing.Imaging.ImageFormat.Png);
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct RECT
    {
        public int Left, Top, Right, Bottom;
    }

    [LibraryImport("user32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static partial bool GetWindowRect(nint hWnd, out RECT rect);

    // --- SendInput -------------------------------------------------------------------------------

    private const uint INPUT_KEYBOARD = 1;
    private const uint KEYEVENTF_KEYUP = 0x0002;

    [StructLayout(LayoutKind.Sequential)]
    private struct KEYBDINPUT
    {
        public ushort wVk;
        public ushort wScan;
        public uint dwFlags;
        public uint time;
        public nint dwExtraInfo;
    }

    // INPUT is a union; MOUSEINPUT is its largest member, so pad the keyboard variant to that size.
    [StructLayout(LayoutKind.Explicit, Size = 40)]
    private struct INPUT
    {
        [FieldOffset(0)] public uint type;
        [FieldOffset(8)] public KEYBDINPUT ki;
    }

    [LibraryImport("user32.dll", SetLastError = true)]
    private static partial uint SendInput(uint nInputs, [In] INPUT[] pInputs, int cbSize);

    private static INPUT Key(int vk, bool down) => new()
    {
        type = INPUT_KEYBOARD,
        ki = new KEYBDINPUT { wVk = (ushort)vk, dwFlags = down ? 0 : KEYEVENTF_KEYUP },
    };

    private static void Send(params INPUT[] inputs)
    {
        var sent = SendInput((uint)inputs.Length, inputs, Marshal.SizeOf<INPUT>());
        if (sent != inputs.Length) throw new InvalidOperationException($"SendInput sent {sent}/{inputs.Length} (error {Marshal.GetLastPInvokeError()})");
    }
}
