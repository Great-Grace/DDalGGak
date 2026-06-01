# Real Keyboard Sound Samples

DDalGGak can use local sample files instead of the generated fallback tones.

## Local Sample Folder

Create this folder:

```sh
mkdir -p "$HOME/Library/Application Support/DDalGGak/Samples"
```

Add one sample per built-in profile:

```text
~/Library/Application Support/DDalGGak/Samples/
  blue.wav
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

DDalGGak loads these files at startup, converts them to the app's playback format, and pre-warms them in memory. If a sample is missing or unreadable, DDalGGak falls back to the built-in generated tone for that profile.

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
