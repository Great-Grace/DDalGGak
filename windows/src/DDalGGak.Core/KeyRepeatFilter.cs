namespace DDalGGak.Core;

/// <summary>
/// The low-level keyboard hook reports a held key as repeated key-downs with no repeat flag,
/// so presses are tracked here using an inline 256-bit bitset: only the first key-down after
/// a key-up plays a sound.
/// </summary>
public sealed class KeyRepeatFilter
{
    private ulong _b0;
    private ulong _b1;
    private ulong _b2;
    private ulong _b3;
    private HashSet<int>? _overflow;

    public bool KeyDown(int virtualKey)
    {
        if ((uint)virtualKey < 64)
        {
            var mask = 1UL << virtualKey;
            var isNew = (_b0 & mask) == 0;
            _b0 |= mask;
            return isNew;
        }
        if ((uint)virtualKey < 128)
        {
            var mask = 1UL << (virtualKey - 64);
            var isNew = (_b1 & mask) == 0;
            _b1 |= mask;
            return isNew;
        }
        if ((uint)virtualKey < 192)
        {
            var mask = 1UL << (virtualKey - 128);
            var isNew = (_b2 & mask) == 0;
            _b2 |= mask;
            return isNew;
        }
        if ((uint)virtualKey < 256)
        {
            var mask = 1UL << (virtualKey - 192);
            var isNew = (_b3 & mask) == 0;
            _b3 |= mask;
            return isNew;
        }
        _overflow ??= [];
        return _overflow.Add(virtualKey);
    }

    public void KeyUp(int virtualKey)
    {
        if ((uint)virtualKey < 64) { _b0 &= ~(1UL << virtualKey); return; }
        if ((uint)virtualKey < 128) { _b1 &= ~(1UL << (virtualKey - 64)); return; }
        if ((uint)virtualKey < 192) { _b2 &= ~(1UL << (virtualKey - 128)); return; }
        if ((uint)virtualKey < 256) { _b3 &= ~(1UL << (virtualKey - 192)); return; }
        _overflow?.Remove(virtualKey);
    }

    public void Reset()
    {
        _b0 = 0;
        _b1 = 0;
        _b2 = 0;
        _b3 = 0;
        _overflow?.Clear();
    }
}
