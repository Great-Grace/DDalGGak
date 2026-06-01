# GitHub Release Notes

DDalGGak can be distributed through GitHub Releases as a private pre-distribution macOS artifact.

## What Gets Published

- `DDalGGak.zip`: a zipped `DDalGGak.app` bundle.
- `SHA256SUMS`: checksum file for `DDalGGak.zip`.

The GitHub workflow builds the artifact from the tagged source, runs `swift test`, runs `Scripts/security_check.sh`, runs `Scripts/test_release_scripts.sh`, packages the app, verifies the ad-hoc signature, and creates a draft GitHub Release for tags that match `v*.*.*`.

For installing directly from source, see [Install.md](Install.md).

The app's `Update` button downloads the latest `DDalGGak.zip` and `SHA256SUMS` from GitHub Releases, verifies the zip checksum, replaces the current app, and relaunches.

The updater does not embed GitHub credentials. For a private repository, direct download works only if the release assets are accessible to the running app without a token; otherwise use the source install/update commands from [Install.md](Install.md).

## Local-Only Security Boundary

DDalGGak is a 100% local keyboard-sound utility:

- It does not use network APIs at runtime.
- It does not send key events, settings, audio data, or diagnostics to a service.
- It does not store typed characters.
- It treats key events as transient local triggers for audio playback.

## macOS Permission Boundary

DDalGGak requires macOS keyboard-monitoring permission to hear global key-down events outside its own window. The app copy must keep this framed as local sound playback, not text capture.

Expected user-facing permissions:

- Accessibility
- Input Monitoring

## Signing Boundary

The GitHub artifact is ad-hoc signed for local testing and checksum verification. It is not notarized and is not a Gatekeeper-friendly public release.

A public production download should wait until the project has paid Apple Developer Program access for Developer ID signing and notarization.

## Release Procedure

1. Make sure the terminal dry-run passes:

```sh
Scripts/release_github.sh --version v0.1.0 --dry-run
```

2. Create and push a semver tag through the release helper:

```sh
Scripts/release_github.sh --version v0.1.0
```

3. GitHub Actions will run the same gates and create a draft Release.
4. Download `DDalGGak.zip` and verify:

```sh
shasum -a 256 -c SHA256SUMS
codesign --verify --deep --strict DDalGGak.app
```

5. Keep the release as draft unless you intentionally want to publish an ad-hoc local-testing artifact.

## Local Version Overrides

The package script accepts local metadata overrides:

```sh
DDALGGAK_VERSION=0.1.1 DDALGGAK_BUILD_NUMBER=2 Scripts/package_app.sh
```

Leave `BUNDLE_IDENTIFIER` at the default `dev.local.ddalggak` for private builds unless you intentionally want macOS to treat the app as a different identity.
