# DDalGGak

DDalGGak is a local macOS utility that plays a selected mechanical keyboard sound profile when global key-down events occur.

## Local Development

```sh
swift test
Scripts/security_check.sh
Scripts/package_app.sh
Scripts/release_github.sh --version v0.1.0 --dry-run
```

Packaged local artifacts are written to `dist/`:

- `dist/DDalGGak.app`
- `dist/DDalGGak.zip`
- `dist/SHA256SUMS`

## Privacy Model

DDalGGak is designed as a 100% local app:

- No runtime network dependency.
- No typed-character storage.
- No keypress history logs.
- No remote analytics, telemetry, or crash upload.

See [Docs/Privacy.md](Docs/Privacy.md) and [SECURITY.md](SECURITY.md).

## GitHub Release Flow

The repository includes `.github/workflows/release.yml`.

- Pull requests and pushes to `main` run tests, security checks, packaging, signature verification, and packaged smoke tests.
- Tags matching `v*.*.*` create a draft GitHub Release with `DDalGGak.zip` and `SHA256SUMS`.
- GitHub artifacts are ad-hoc signed local-testing builds, not notarized production releases.

Terminal release dry-run:

```sh
Scripts/release_github.sh --version v0.1.0 --dry-run
```

Actual tag-driven release:

```sh
Scripts/release_github.sh --version v0.1.0
```

See [Docs/GitHubRelease.md](Docs/GitHubRelease.md) for release procedure and [Docs/Distribution.md](Docs/Distribution.md) for the Apple Developer ID boundary.
