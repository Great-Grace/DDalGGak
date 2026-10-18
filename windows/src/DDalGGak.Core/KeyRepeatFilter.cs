namespace DDalGGak.Core;

/// <summary>
/// The low-level keyboard hook reports a held key as repeated key-downs with no repeat flag,
/// so presses are tracked here: only the first key-down after a key-up plays a sound.
/// </summary>
public sealed class KeyRepeatFilter
{
    private readonly HashSet<int> _held = [];

    public bool KeyDown(int virtualKey) => _held.Add(virtualKey);

    public void KeyUp(int virtualKey) => _held.Remove(virtualKey);

    public void Reset() => _held.Clear();
}
