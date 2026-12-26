# GitHub Release Notes

DDalGGak is distributed through GitHub Releases.

## What Gets Published

- `DDalGGak-<version>-macos-arm64.zip`: zipped `DDalGGak.app` bundle (macOS 14+, Apple Silicon).
- `SHA256SUMS`: SHA-256 checksum file for the macOS archive.
- `DDalGGak-<version>-windows-x64.zip` (+ `.sha256`): self-contained single-file Windows x64 executable (built via `.github/workflows/windows.yml`).

The GitHub workflow builds from tagged source (`v*.*.*`), runs `swift test`, runs `Scripts/security_check.sh`, runs `Scripts/test_release_scripts.sh`, packages the app, verifies the ad-hoc signature, runs the packaged smoke test, and drafts a GitHub Release.

For installing directly from source, see [Install.md](Install.md).

## Local-Only Security Boundary

DDalGGak is a 100% local keyboard-sound utility:

- It does not use network APIs at runtime.
- It does not send key events, settings, audio data, or diagnostics to any service.
- It does not store typed characters.
- It treats key events as transient local triggers for audio playback.

## macOS Permission Boundary

DDalGGak requires macOS keyboard-monitoring permission to hear global key-down events outside its own window:

- Input Monitoring (required; a listen-only event tap)
- Accessibility (requested only if macOS still refuses the tap)

## Signing Boundary

Current GitHub artifacts are **ad-hoc signed** for checksum verification and direct installation. They are **not notarized** by Apple and do not carry a paid Developer ID signature or Windows Authenticode signature.

Users should verify `SHA256SUMS` and follow the first-launch approval steps in [Install.md](Install.md).

## Release Procedure

1. Run the local dry-run gate:

```sh
Scripts/release_github.sh --version v1.1.0 --dry-run
```

2. Create and push a semver tag through the release helper:

```sh
Scripts/release_github.sh --version v1.1.0
```

3. GitHub Actions runs the same checks and creates a draft Release.
4. Verify the downloaded artifact:

```sh
shasum -a 256 -c SHA256SUMS
codesign --verify --deep --strict DDalGGak.app
```

## Local Version Overrides

```sh
DDALGGAK_VERSION=1.1.1 DDALGGAK_BUILD_NUMBER=2 Scripts/package_app.sh
```
