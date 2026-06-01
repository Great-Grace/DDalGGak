# DDalGGak

DDalGGak is a 100% local macOS menu bar app that plays a selected mechanical keyboard sound whenever a global key-down event occurs.

The current build is meant for private/local use from GitHub source. It does not need a paid Apple Developer account for local installation, but it is not notarized and should not be treated as a public production download yet.

## What It Does

- Runs as a menu bar utility on macOS.
- Plays local keyboard sound profiles: Blue Click, Brown Tactile, Red Linear, and Deep Thock.
- Uses real local sample files when present, with generated tones only as fallback.
- Warms the audio engine before listening so key-down to sound scheduling stays low-latency.
- Stores only local preferences such as selected profile and enabled state.
- Migrates older local settings from the previous app name to `DDalGGak` automatically.

## Install From This Private Repo

Requirements:

- macOS 14 or newer
- Xcode or Xcode Command Line Tools
- Access to this private GitHub repository

```sh
git clone https://github.com/Great-Grace/DDalGGak.git
cd DDalGGak
swift test
Scripts/package_app.sh
cp -R dist/DDalGGak.app /Applications/
open /Applications/DDalGGak.app
```

## macOS Permissions

DDalGGak needs these permissions to hear global key-down events outside its own menu bar panel:

- Accessibility
- Input Monitoring

After first launch, open macOS `System Settings -> Privacy & Security`, enable DDalGGak in both sections, then quit and reopen the app if macOS asks for it.

DDalGGak does not store typed characters, keypress history, clipboard content, screenshots, window titles, or analytics.

## Build And Verify

```sh
swift test
Scripts/security_check.sh
Scripts/test_release_scripts.sh
Scripts/package_app.sh
codesign --verify --deep --strict dist/DDalGGak.app
dist/DDalGGak.app/Contents/MacOS/DDalGGak \
  --smoke \
  --profile blue \
  --simulate-key-count 100 \
  --latency-log dist/smoke-latency.json \
  --startup-log dist/smoke-startup.json
```

The package script writes:

- `dist/DDalGGak.app`
- `dist/DDalGGak.zip`
- `dist/SHA256SUMS`

## GitHub Release Flow

The repository includes `.github/workflows/release.yml`.

- Pull requests and pushes to `main` run tests, security checks, packaging, signature verification, and a packaged smoke test.
- Tags matching `v*.*.*` create a draft GitHub Release with `DDalGGak.zip` and `SHA256SUMS`.
- GitHub artifacts are ad-hoc signed local-testing builds, not notarized production releases.

Local release dry-run:

```sh
Scripts/release_github.sh --version v0.1.0 --dry-run
```

Actual tag-driven draft release:

```sh
Scripts/release_github.sh --version v0.1.0
```

## Security Boundary

DDalGGak is designed as a local-only app:

- No runtime network dependency.
- No remote analytics, telemetry, crash upload, sync, or updater.
- No typed-character storage.
- No keypress history logs.
- No repository secrets required by local packaging.

See [Docs/Privacy.md](Docs/Privacy.md), [Docs/Install.md](Docs/Install.md), [Docs/GitHubRelease.md](Docs/GitHubRelease.md), and [SECURITY.md](SECURITY.md).

## Real Keyboard Samples

Drop real samples into:

```text
~/Library/Application Support/DDalGGak/Samples/
```

Use `blue.wav`, `brown.wav`, `red.wav`, or `thock.wav` to override each built-in profile. See [Docs/Sounds.md](Docs/Sounds.md) for supported formats and safe sample sources.

## Apple Developer Account Boundary

Local builds and private GitHub source installation work without a paid Apple Developer account.

A public macOS download should wait for Developer ID signing and notarization through the paid Apple Developer Program. Until then, GitHub release artifacts are private/pre-distribution testing assets.
