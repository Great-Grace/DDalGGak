# Security Policy

## Scope

DDalGGak is a 100% local macOS utility. Security review should focus on preserving that local boundary, minimizing macOS permissions, and keeping GitHub release automation narrow.

## Local-Only Guarantees

- No runtime networking.
- No remote analytics, telemetry, crash upload, sync, update feed, or profile download.
- No typed-character storage.
- No keypress history logs.
- No screenshots, window titles, clipboard reads, contacts, calendar, camera, microphone, location, or Apple Events access.

## Required Local Permissions

DDalGGak may request only the permissions needed to observe global key-down events and play local sounds:

- Input Monitoring (required; a listen-only event tap)
- Accessibility (requested only if macOS still refuses the tap)

Any new permission, entitlement, network API, or persistent key-event storage is a security-sensitive change and must include a written rationale plus tests or scanner coverage.

## Release Security

GitHub Releases are used only for pre-distribution artifacts until Developer ID signing and notarization are available.

Release workflow rules:

- Use least-privilege `GITHUB_TOKEN` permissions.
- Do not use `pull_request_target`.
- Do not read repository secrets.
- Keep checkout credentials from persisting in the repository.
- Run `swift test`, `Scripts/security_check.sh`, package verification, and a packaged smoke test before creating release assets.
- Publish `SHA256SUMS` with every release asset.

## Reporting

Until a public security contact is chosen, report security issues privately to the repository owner. Do not publish proof-of-concept key capture, workflow token abuse, or release artifact tampering details before a fix is available.
