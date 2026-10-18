namespace DDalGGak.Core;

public enum KeyCategory
{
    Standard,
    Spacebar,
    EnterBackspace,
    Modifier,
}

/// <summary>
/// Maps Windows virtual-key codes to the sample category and stereo position, mirroring the macOS
/// keyCode tables in Sources/DDalGGakCore/KeyPressEvent.swift.
/// </summary>
public static class WindowsKeys
{
    public const int Space = 0x20;

    private static readonly HashSet<int> EnterBackspaceKeys =
    [
        0x0D, // Enter
        0x08, // Backspace
        0x2E, // Delete
        0x09, // Tab
        0x1B, // Esc
    ];

    private static readonly HashSet<int> ModifierKeys =
    [
        0x10, 0x11, 0x12, // Shift, Ctrl, Alt
        0xA0, 0xA1, 0xA2, 0xA3, 0xA4, 0xA5, // left/right Shift, Ctrl, Alt
        0x5B, 0x5C, // Windows keys
        0x14, // Caps Lock
    ];

    // Columns of a US layout, left to right, so typing sweeps across the stereo field.
    private static readonly Dictionary<int, float> Pans = BuildPans();

    public static KeyCategory Category(int virtualKey) => virtualKey switch
    {
        Space => KeyCategory.Spacebar,
        _ when EnterBackspaceKeys.Contains(virtualKey) => KeyCategory.EnterBackspace,
        _ when ModifierKeys.Contains(virtualKey) => KeyCategory.Modifier,
        _ => KeyCategory.Standard,
    };

    public static float Pan(int virtualKey) => Pans.GetValueOrDefault(virtualKey, 0f);

    private static Dictionary<int, float> BuildPans()
    {
        var pans = new Dictionary<int, float>();
        void Set(float pan, params int[] keys)
        {
            foreach (var key in keys) pans[key] = pan;
        }

        // A Q Z 1 ` Esc Tab LShift LCtrl LAlt LWin Caps
        Set(-0.22f, 'A', 'Q', 'Z', '1', 0xC0, 0x1B, 0x09, 0xA0, 0xA2, 0xA4, 0x5B, 0x14);
        Set(-0.11f, 'S', 'W', 'X', '2', 'D', 'E', 'C', '3');
        Set(0f, 'F', 'R', 'V', '4', 'G', 'T', 'B', '5', 'H', 'Y', 'N', '6', Space);
        Set(0.11f, 'J', 'U', 'M', '7', 'K', 'I', 0xBC, '8');
        // L O . 9 ; P / 0 ' [ = - ] \ Enter Backspace Delete RShift RCtrl RAlt RWin arrows
        Set(0.22f, 'L', 'O', 0xBE, '9', 0xBA, 'P', 0xBF, '0', 0xDE, 0xDB, 0xBB, 0xBD, 0xDD, 0xDC,
            0x0D, 0x08, 0x2E, 0xA1, 0xA3, 0xA5, 0x5C, 0x25, 0x26, 0x27, 0x28);
        return pans;
    }
}
