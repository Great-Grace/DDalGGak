# DDalGGak Privacy Notes

DDalGGak plays local sounds in response to key-down events. It must stay local-only, avoid text capture, and explain OS input permissions clearly.

## 100% Local-Only Guarantee

DDalGGak must not send keyboard activity, settings, profile choices, diagnostics, audio data, or any typed-character information to a network service. The app should have no runtime network dependency for normal operation.

Updates: the app bundles no auto-updater and makes no network requests, including update checks. If auto-update is added later, this document and `Scripts/security_check.sh` must be updated first, and update checks must not include keyboard activity or settings.

Allowed local storage:

- The selected sound profile.
- Non-sensitive app preferences (enabled state, volume, variation intensity).
- Local migration metadata.

Current local preferences live at:
- **macOS:** `~/Library/Application Support/DDalGGak/settings.json`
- **Windows:** `%APPDATA%\DDalGGak\settings.json`

Not allowed:

- Typed characters.
- Full key sequences.
- Per-key event logs.
- Screenshots, active-window titles, or document contents.
- Remote analytics, telemetry, crash uploads, or profile sync.

## No Typed-Character Storage

DDalGGak responds to hardware-style key events without recording the resulting text. The app uses transient virtual key codes in memory solely to choose a sound category and stereo position, and never persists key codes, typed characters, composed text, or input sequences.

Implementation rules:

- Treat key events as momentary triggers.
- Do not call text interpretation APIs to derive typed strings for logging or storage.
- Do not write keypress history to logs.
- Keep test fixtures synthetic and free of real user input.

## OS Permission Implications

### macOS

Global key observation on macOS is privacy-sensitive:

- `CGEvent.tapCreate(...)` (listen-only event tap) requires Input Monitoring trust on modern macOS, and Accessibility trust only if macOS still refuses the tap.

Official references:

- [CGEvent.tapCreate](https://developer.apple.com/documentation/coregraphics/cgevent/1454426-tapcreate)
- [AXIsProcessTrustedWithOptions](https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions)
- [Protecting app access to user data](https://support.apple.com/en-ca/guide/security/secc01781f46/web)

### Windows

- DDalGGak registers a low-level keyboard hook (`WH_KEYBOARD_LL`) that reads only the virtual-key code (`vkCode`) and down/up message type (`WM_KEYDOWN`/`WM_KEYUP`/`WM_SYSKEYDOWN`/`WM_SYSKEYUP`). Characters are never translated or stored.

## Permission UX Rules

The permission UI must explain:

- DDalGGak listens for key-down events only to play sounds.
- DDalGGak does not store typed characters.
- DDalGGak does not send input data off the device.
- If permission is denied or revoked, global keypress sounds are disabled until permission is restored.
