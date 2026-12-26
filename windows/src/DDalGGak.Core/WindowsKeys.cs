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
    private const int TableSize = 256;

    private static readonly KeyCategory[] CategoryTable = BuildCategories();
    private static readonly float[] PanTable = BuildPans();

    public static KeyCategory Category(int virtualKey) =>
        (uint)virtualKey < TableSize ? CategoryTable[virtualKey] : KeyCategory.Standard;

    public static float Pan(int virtualKey) =>
        (uint)virtualKey < TableSize ? PanTable[virtualKey] : 0f;

    private static KeyCategory[] BuildCategories()
    {
        var table = new KeyCategory[TableSize];
        table[Space] = KeyCategory.Spacebar;

        ReadOnlySpan<int> enterBackspace =
        [
            0x0D, // Enter
            0x08, // Backspace
            0x2E, // Delete
            0x09, // Tab
            0x1B, // Esc
        ];
        foreach (var key in enterBackspace) table[key] = KeyCategory.EnterBackspace;

        ReadOnlySpan<int> modifiers =
        [
            0x10, 0x11, 0x12, // Shift, Ctrl, Alt
            0xA0, 0xA1, 0xA2, 0xA3, 0xA4, 0xA5, // left/right Shift, Ctrl, Alt
            0x5B, 0x5C, // Windows keys
            0x14, // Caps Lock
        ];
        foreach (var key in modifiers) table[key] = KeyCategory.Modifier;

        return table;
    }

    // Columns of a US layout, left to right, so typing sweeps across the stereo field.
    private static float[] BuildPans()
    {
        var pans = new float[TableSize];
        void Set(float pan, ReadOnlySpan<int> keys)
        {
            foreach (var key in keys) pans[key] = pan;
        }

        // A Q Z 1 ` Esc Tab LShift LCtrl LAlt LWin Caps
        Set(-0.22f, ['A', 'Q', 'Z', '1', 0xC0, 0x1B, 0x09, 0xA0, 0xA2, 0xA4, 0x5B, 0x14]);
        Set(-0.11f, ['S', 'W', 'X', '2', 'D', 'E', 'C', '3']);
        Set(0f, ['F', 'R', 'V', '4', 'G', 'T', 'B', '5', 'H', 'Y', 'N', '6', Space]);
        Set(0.11f, ['J', 'U', 'M', '7', 'K', 'I', 0xBC, '8']);
        // L O . 9 ; P / 0 ' [ = - ] \ Enter Backspace Delete RShift RCtrl RAlt RWin arrows
        Set(0.22f, [
            'L', 'O', 0xBE, '9', 0xBA, 'P', 0xBF, '0', 0xDE, 0xDB, 0xBB, 0xBD, 0xDD, 0xDC,
            0x0D, 0x08, 0x2E, 0xA1, 0xA3, 0xA5, 0x5C, 0x25, 0x26, 0x27, 0x28
        ]);
        return pans;
    }
}
