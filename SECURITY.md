# Security Policy

## Scope

DDalGGak is a 100% local keyboard-sound utility with an explicit user-initiated updater. Security review should focus on preserving the local keyboard/input boundary, minimizing macOS permissions, and keeping GitHub release automation narrow.

## Local-Only Guarantees

- No networking for keyboard monitoring or sound playback.
- No remote analytics, telemetry, crash upload, sync, background update feed, or profile download.
- The only app network path is the user-initiated updater, which downloads `DDalGGak.zip` and `SHA256SUMS` from GitHub Releases and verifies SHA256 before relaunch.
- No typed-character storage.
- No keypress history logs.
- No screenshots, window titles, clipboard reads, contacts, calendar, camera, microphone, location, or Apple Events access.

## Required Local Permissions

DDalGGak may request only the permissions needed to observe global key-down events and play local sounds:

- Accessibility
- Input Monitoring

Any new permission, entitlement, network API beyond the user-initiated updater, or persistent key-event storage is a security-sensitive change and must include a written rationale plus tests or scanner coverage.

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
