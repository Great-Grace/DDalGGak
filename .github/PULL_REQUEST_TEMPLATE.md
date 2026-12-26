## Summary

Describe what changed and why.

## Checklist

- [ ] Keeps native apps 100% local-only (no networking, telemetry, or typed-character storage).
- [ ] Any new audio or third-party assets have verified redistribution rights and are documented in `THIRD_PARTY_LICENSES.md`.
- [ ] Original contributions are submitted under `LICENSE` (MITNC-1.0).

## Verification

List the exact commands you ran and their results (or note what could not be run locally):

- `python3 Scripts/prepare_sound_assets.py --verify-only`:
- `swift test`:
- `bash Scripts/security_check.sh`:
- `bash Scripts/test_release_scripts.sh`:
- `bash Scripts/verify_ui_simplicity.sh`:
- `bash Scripts/check_localizations.sh`:
- `dotnet test --project windows/tests/DDalGGak.Core.Tests`:
