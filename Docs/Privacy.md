# DDalGGak Privacy Notes

DDalGGak plays local sounds in response to key-down events. It must stay local-only, avoid text capture, and explain macOS input permissions clearly.

## 100% Local-Only Guarantee

DDalGGak must not send keyboard activity, settings, profile choices, diagnostics, audio data, or any typed-character information to a network service. The app has no network dependency for keyboard monitoring or sound playback.

Allowed local storage:

- The selected sound profile.
- Non-sensitive app preferences.
- Local app version or migration metadata.

Current local preferences live at `~/Library/Application Support/DDalGGak/settings.json`. If a previous private build used the old app name, DDalGGak migrates that local settings file once and continues writing to the new DDalGGak path.

Not allowed:

- Typed characters.
- Full key sequences.
- Per-key event logs.
- Screenshots, active-window titles, or document contents.
- Remote analytics, telemetry, crash uploads, or profile sync.

## User-Initiated Update Check

The `Update` button is allowed to contact GitHub Releases only after the user clicks it. That path may download:

- `DDalGGak.zip`
- `SHA256SUMS`

The updater must verify the downloaded zip against `SHA256SUMS` before installing it. It must not embed GitHub tokens, send keyboard/input data, upload diagnostics, run in the background, or check for updates automatically.

## No Typed-Character Storage

DDalGGak should respond to hardware-style key events without recording the resulting text. The app may use transient virtual key codes in memory to choose whether to play a sound, but it must not persist key codes, typed characters, composed text, or input sequences.

Implementation rules:

- Treat key events as momentary triggers.
- Do not call text interpretation APIs to derive typed strings for logging or storage.
- Do not write keypress history to logs.
- Keep test fixtures synthetic and free of real user input.

## macOS Permission Implication

Global key observation on macOS is privacy-sensitive. Apple documents two relevant constraints:

- `CGEvent.tapCreate(...)` event taps can observe key-up and key-down events only when the process is root or "Access for assistive devices" is enabled, and the tap can fail if the requested events are not permitted.
- `NSEvent.addGlobalMonitorForEvents(...)` can observe events from other apps, but key-related events require Accessibility trust.

Official references:

- [CGEvent.tapCreate](https://developer.apple.com/documentation/coregraphics/cgevent/1454426-tapcreate)
- [NSEvent global event monitor](https://developer.apple.com/documentation/appkit/nsevent/addglobalmonitorforevents%28matching%3Ahandler%3A%29)
- [AXIsProcessTrustedWithOptions](https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions)
- [Protecting app access to user data](https://support.apple.com/en-ca/guide/security/secc01781f46/web)

For DDalGGak, this means the app must present its permission request as a local keyboard-sound feature, not as text capture. On modern macOS, users should expect to manage input-related trust in System Settings privacy controls, including Accessibility and/or Input Monitoring depending on the final implementation path and OS behavior.

## Permission UX Rules

The permission UI must explain:

- DDalGGak listens for key-down events only to play sounds.
- DDalGGak does not store typed characters.
- DDalGGak does not send input data off the Mac.
- If permission is denied or revoked, global keypress sounds are disabled until permission is restored.

The app should check trust status before enabling global key observation and should handle a failed `CGEventTap` or monitor setup as a permission or system-policy state, not as a crash.
