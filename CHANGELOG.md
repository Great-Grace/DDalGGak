# Changelog

All notable changes to DDalGGak are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Replaced all third-party switch recordings with 100% original clean-room physical-modeling synthesized audio (`Scripts/prepare_sound_assets.py`, 36 WAV files shared by macOS and Windows) with built-in acoustic QA verification (`--verify-only`).
- Adopted **MIT + NO CLAUDE License (MITNC-1.0)** (`LicenseRef-MITNC-1.0`) for all original code, synthesized audio, and documentation (`LICENSE`).
- Added `THIRD_PARTY_LICENSES.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, issue templates, and PR template.
- Added unit tests for `RealtimeKeySoundMixer` and `AVAudioEngineKeySoundPlayer` lifecycle and scheduling latency.

### Changed (Performance & Architecture)
- **macOS (`DDalGGakCore` / `DDalGGakMac` / `DDalGGakApp`):**
  - Replaced 32-unit `AVAudioPlayerNode` + `AVAudioUnitVarispeed` graph with a single real-time-safe `AVAudioSourceNode` + `RealtimeKeySoundMixer` (contiguous sample slab, `os_unfair_lock` POD ring buffer, true equal-power stereo panning, idle zero-return fast path, engine pause when disabled, and automatic device configuration change recovery).
  - Replaced per-keystroke `switch` statements in `KeyPressEvent` with 128-entry lookup tables and inline 256-bit `KeyCodeBitset` in `GlobalKeyboardMonitor` (plus `CFMachPortInvalidate` on stop).
  - Added `SoundProfileCatalog` dictionary index, `KeySoundEngine` last-profile cache, zero-allocation `SoundLayer.renderInto` & peak scan, and slider-scrubbing deferred settings persistence.
- **Windows (`DDalGGak.Core` / `DDalGGak.Windows`):**
  - Replaced `HashSet`/`Dictionary` lookups with 256-entry lookup tables (`WindowsKeys`) and an inline 256-bit bitset (`KeyRepeatFilter`).
  - Converted `KeySoundMixer.Voice` to a contiguous `struct` array with idle fast path, hoisted volume gains, and conditional clamping.
  - Optimized `WavFile.Read` with single-buffer `BinaryPrimitives` decoding and integer-indexed `SoundBank` lookup.
  - Eliminated `Marshal.PtrToStructure` overhead in `KeyboardHook` via `Marshal.ReadInt32`.
  - Pre-froze accent `SolidColorBrush` instances in `MainWindow` and debounced slider settings writes in `App`.

### Removed
- Removed all commercial website, domain, payment, and cloud-hosting code and scripts so the repository is strictly a clean, local-only native macOS + Windows project.

## [1.1.0] - 2026-10-18

### Added
- Native Windows app (`windows/`, .NET 10 WPF) sharing sound assets and 9-language translations with macOS.
- Windows CI workflow with `--smoke` and `--selftest` (window capture, `SendInput` hook check, virtual audio loopback latency).
- Full 9-language localization (`en`, `ko`, `ja`, `zh-Hans`, `es`, `de`, `fr`, `hi`, `ar` with RTL support).

## [1.0.0] - 2026-10-16

### Added
- Initial macOS 14+ menu bar app release (Apple Silicon) with four switch profiles (`blue`, `brown`, `red`, `thock`), volume & per-keystroke variation controls, listen-only Input Monitoring permission flow, and local-only JSON settings persistence.
