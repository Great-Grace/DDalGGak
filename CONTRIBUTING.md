# Contributing to DDalGGak

Thank you for your interest in contributing to DDalGGak!

## License & Contribution Terms

This project is distributed under the **MIT + NO CLAUDE License (MITNC-1.0)** (`LicenseRef-MITNC-1.0`), a **source-available** license (not OSI-approved open source). By submitting a pull request, you agree that your original contributions are licensed under [`LICENSE`](LICENSE), and that you are not an Excluded Party as defined in Section 2 of `LICENSE`.

Third-party dependencies remain under their own licenses documented in [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md).

## Development Setup

### macOS App (Swift 5.10+, macOS 14+)

```sh
python3 Scripts/prepare_sound_assets.py --verify-only
swift test
bash Scripts/security_check.sh
bash Scripts/test_release_scripts.sh
bash Scripts/verify_ui_simplicity.sh
bash Scripts/check_localizations.sh
DDALGGAK_VERSION=0.0.0-dev bash Scripts/package_app.sh
dist/DDalGGak.app/Contents/MacOS/DDalGGak --smoke --profile blue --simulate-key-count 100
```

### Windows App (.NET 10 SDK, WPF)

```sh
cd windows
dotnet test --project tests/DDalGGak.Core.Tests
```

## Non-Negotiable Rules

1. **100% Local-Only Guarantee:** Never introduce runtime networking, telemetry, analytics, auto-updaters, or persistent keystroke logging. `Scripts/security_check.sh` enforces this boundary.
2. **Minimal Permissions:** Only Input Monitoring (and Accessibility fallback if macOS requires it) are permitted on macOS. On Windows, only virtual-key codes and up/down states are read.
3. **UI Simplicity:** Follow `Scripts/verify_ui_simplicity.sh` — keep the menu bar panel clean, dark, compact, and free of unnecessary chrome.
4. **Audio Asset Provenance:** Keep bundled audio 100% original via `Scripts/prepare_sound_assets.py`. Do **not** commit third-party recordings without explicit, verifiable redistribution permission.
5. **Localizations:** Keep all 9 supported languages (`en`, `ko`, `ja`, `zh-Hans`, `es`, `de`, `fr`, `hi`, `ar`) passing `Scripts/check_localizations.sh`.

## Pull Request Process

1. Create a focused branch from `main`.
2. Run all relevant checks listed above.
3. Fill out the PR template accurately, noting any platform tests you could not run locally.
