<div align="center">

<img src="Assets/DDalGGakIcon.svg" width="88" height="88" alt="DDalGGak icon" />

# DDalGGak (딸깍)

**Ultra-low-latency mechanical keyboard sounds for macOS and Windows — 100% local, zero telemetry, 100% original synthesized audio.**

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)
![macOS 14+ (Apple Silicon)](https://img.shields.io/badge/macOS-14%2B%20Apple%20Silicon-000000?logo=apple)
![Windows 10/11 (x64)](https://img.shields.io/badge/Windows-10%2F11%20x64-0078D4?logo=windows)
![Languages: 9](https://img.shields.io/badge/i18n-9%20languages-4c1)
![Local-Only](https://img.shields.io/badge/Privacy-100%25%20local--only-2ea44f)

<br />

<img src="Assets/preview-macos.png" width="320" alt="DDalGGak macOS menu bar panel" />

</div>

---

## Highlights

- **Sub-millisecond real-time audio:**
  - **macOS:** Single `AVAudioSourceNode` backed by a real-time-safe stereo mixer (`RealtimeKeySoundMixer`) using a contiguous sample slab, `os_unfair_lock` POD ring buffer, equal-power stereo panning, idle zero-return fast path, engine pause when disabled, and automatic device-change recovery.
  - **Windows:** WASAPI shared-mode output (`NAudio.Wasapi`) with a 24-voice contiguous `struct` mixer and low-level keyboard hook (`WH_KEYBOARD_LL`).
- **100% original clean-room audio:** All 36 switch WAV takes (`44.1 kHz / 16-bit mono`) are deterministically generated via physical modeling in [`Scripts/prepare_sound_assets.py`](Scripts/prepare_sound_assets.py) — zero third-party recordings, zero external attribution obligations.
- **Organic typing feel:** 6-take round-robin rotation per standard key, separate spacebar / enter-backspace / modifier physics, left-to-right stereo key-position panning, configurable per-keystroke pitch/level variation, and inline 256-bit auto-repeat suppression.
- **100% local-only privacy:** Zero runtime networking, telemetry, analytics, crash uploads, auto-updaters, or typed-character storage.
- **9 languages built in:** `en`, `ko`, `ja`, `zh-Hans`, `es`, `de`, `fr`, `hi`, `ar` (including RTL layout).

---

## Switch Profiles

All sounds are generated offline at `-1.2 dBFS` peak normalization with cascaded high-pass filtering (no sub-150 Hz boom / TR-808 kick artifacts):

| Profile ID | Label | Feel | Duration | Standard Centroid | Spacebar Centroid | Sub-150 Hz Energy |
|---|---|---|---:|---:|---:|---:|
| `blue` | Kailh Box White | Crisp click-bar snap with micro-bounce | 140 ms | 4,761 Hz | 2,826 Hz | 0.11% |
| `brown` | Cherry MX Brown | Subtle tactile bump with PBT warmth | 138 ms | 2,616 Hz | 1,857 Hz | 0.82% |
| `red` | Cherry MX Red | Clean, smooth linear bottom-out | 132 ms | 2,670 Hz | 1,984 Hz | 0.49% |
| `thock` | NovelKeys Cream | Deep, damped creamy thock | 152 ms | 1,052 Hz | 859 Hz | 2.65% |

> **Tip:** To regenerate or verify all 36 WAV files locally:
> ```sh
> python3 Scripts/prepare_sound_assets.py               # regenerate + QA
> python3 Scripts/prepare_sound_assets.py --verify-only # verify existing assets
> ```

---

## Performance Benchmarks

Measured locally on Apple Silicon (macOS):

- **macOS `play()` scheduling latency (1,000-keystroke burst):** p95 **`0.0026 ms`** (`2.6 µs`, down from `0.009 ms` prior to the single-unit mixer rewrite)
- **Unit test suite:** 53 / 53 tests passing (`DDalGGakCoreTests`, `DDalGGakMacTests`, `DDalGGakAppTests`)
- **Idle CPU:** Audio engine pauses completely when sounds are disabled; idle render returns immediately after zeroing output buffers

---

## Quick Start

### macOS (macOS 14+, Swift 5.10+, Apple Silicon)

```sh
git clone https://github.com/Great-Grace/DDalGGak.git
cd DDalGGak

# Verify audio, security boundary, UI rules, localizations, and tests
python3 Scripts/prepare_sound_assets.py --verify-only
swift test
bash Scripts/security_check.sh
bash Scripts/test_release_scripts.sh
bash Scripts/verify_ui_simplicity.sh
bash Scripts/check_localizations.sh

# Package and smoke-test
DDALGGAK_VERSION=1.1.0 bash Scripts/package_app.sh
codesign --verify --deep --strict dist/DDalGGak.app
dist/DDalGGak.app/Contents/MacOS/DDalGGak --smoke --profile blue --simulate-key-count 100

# Install locally
cp -R dist/DDalGGak.app /Applications/
open /Applications/DDalGGak.app
```

### Windows (Windows 10/11 x64, .NET 10 SDK)

```powershell
git clone https://github.com/Great-Grace/DDalGGak.git
cd DDalGGak\windows
dotnet test --project tests/DDalGGak.Core.Tests
dotnet publish src/DDalGGak.Windows -c Release -p:DDalGGakVersion=1.1.0 -o publish
.\publish\DDalGGak.exe
```

See [**Docs/Install.md**](Docs/Install.md) for Gatekeeper / SmartScreen approval steps, permission setup, troubleshooting, and uninstall instructions.

---

## Permissions & Privacy

| Platform | Permission / Hook | What Is Read | Stored / Sent |
|---|---|---|---|
| **macOS** | Input Monitoring *(Accessibility only if macOS refuses the listen-only tap)* | Transient key-down/up & virtual key code | **Nothing** |
| **Windows** | `WH_KEYBOARD_LL` low-level hook | Transient `vkCode` & down/up state | **Nothing** |

DDalGGak stores only local preferences (`selectedProfileID`, `isEnabled`, `volume`, `variationIntensity`) at `~/Library/Application Support/DDalGGak/settings.json` (macOS) or `%APPDATA%\DDalGGak\settings.json` (Windows).

Full details: [**SECURITY.md**](SECURITY.md) · [**Docs/Privacy.md**](Docs/Privacy.md)

---

## Releases

GitHub Actions builds and verifies macOS (`.github/workflows/release.yml`) and Windows (`.github/workflows/windows.yml`) artifacts on `main` and `v*.*.*` tags:

```sh
Scripts/release_github.sh --version v1.1.0 --dry-run
```

See [**Docs/GitHubRelease.md**](Docs/GitHubRelease.md) for signing boundaries and checksum verification.

---

## License

> **Source-Available License (Not OSI Open Source)**

Original DDalGGak source code, UI, localizations, icons, scripts, documentation, and bundled synthesized audio are licensed under the [**MIT + NO CLAUDE License (MITNC-1.0)**](LICENSE) (`LicenseRef-MITNC-1.0`).

- **Permitted for everyone else:** use, copy, modify, merge, publish, distribute, sublicense, and/or sell.
- **Excluded under Section 2:** Anthropic, PBC, its Affiliates, and its automated systems (Claude, Claude Code, ClaudeBot, etc.).

Third-party software dependencies (Windows `NAudio.Wasapi`, MIT) remain under their respective upstream licenses — see [**THIRD_PARTY_LICENSES.md**](THIRD_PARTY_LICENSES.md).

---

## Contributing

Contributions are welcome under `MITNC-1.0`. Please read [**CONTRIBUTING.md**](CONTRIBUTING.md) and [**CODE_OF_CONDUCT.md**](CODE_OF_CONDUCT.md) before opening a pull request.
