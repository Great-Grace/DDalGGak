# Real Keyboard Sound Samples

DDalGGak ships with short CC0 real-keyboard multi-samples and can also use local sample files instead of the bundled defaults.

## Built-In Samples

Bundled samples are generated from BigSoundBank recordings by Joseph SARDIN. The source pages state CC0/public-domain-equivalent terms. Each profile includes several short keystroke excerpts so rapid typing does not repeat the exact same waveform every time.

| Profile | Source |
| --- | --- |
| Blue Click | Quick Keyboard, sound 1734 |
| Brown Tactile | Computer Keyboard, sound 0229 |
| Red Linear | Quick iMac Keyboard, sound 1731 |
| Deep Thock | Slow Keyboard, sound 1733 |

The audit trail lives in `Sources/DDalGGakMac/Resources/BuiltInSamples/LICENSE.md`.

To regenerate the built-in sample clips:

```sh
swift Scripts/generate_builtin_samples.swift
```

This script downloads source recordings at build time only. The shipped app does not fetch samples at runtime.

## Local Sample Folder

Create this folder:

```sh
mkdir -p "$HOME/Library/Application Support/DDalGGak/Samples"
```

Add one or more samples per built-in profile:

```text
~/Library/Application Support/DDalGGak/Samples/
  blue.wav
  blue-01.wav
  blue-02.wav
  brown.wav
  red.wav
  thock.wav
```

Supported formats:

- `wav`
- `caf`
- `aiff`
- `aif`
- `mp3`
- `m4a`

DDalGGak loads these files at startup, converts them to the app's playback format, and pre-warms them in memory. If a local sample is missing or unreadable, DDalGGak falls back to the bundled CC0 sample. If the bundled sample is missing too, it uses the generated tone for that profile.

## Recommended Sources

Use only sounds you recorded yourself or sounds whose license explicitly allows app use and redistribution.

Good starting points:

- Mechvibes community sound packs, after checking each pack's license.
- Thock sound packs, after checking each pack's license.
- Freesound sounds marked CC0 or otherwise compatible.
- Pixabay sound effects, after checking the license for the specific file.
- BigSoundBank sounds marked public-domain-equivalent/CC0.

Avoid:

- Ripping YouTube keyboard sound tests.
- Copying commercial keyboard app assets.
- Bundling community packs without a clear license.
- Shipping samples with CC BY-NC or other non-commercial-only terms.

## Quick Test

After adding samples:

```sh
Scripts/package_app.sh
open dist/DDalGGak.app
```

Switch profiles in the menu bar panel. Any profile with a matching local sample file should use that real sample immediately after app restart.
