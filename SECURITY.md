# Security Policy

## Scope

DDalGGak is a 100% local utility for macOS and Windows. Security review should focus on preserving that local boundary, minimizing OS permissions, and keeping GitHub release automation narrow.

## Local-Only Guarantees

- No runtime networking.
- No remote analytics, telemetry, crash upload, sync, update feed, or profile download.
- No typed-character storage.
- No keypress history logs.
- No screenshots, window titles, clipboard reads, contacts, calendar, camera, microphone, location, or Apple Events access.

## Required Local Permissions

DDalGGak requests only the permissions needed to observe global key-down events and play local sounds:

- **macOS:**
  - Input Monitoring (required; a listen-only `CGEventTap`)
  - Accessibility (requested only if macOS still refuses the tap)
- **Windows:**
  - Low-level keyboard hook (`WH_KEYBOARD_LL`) reading only virtual-key codes and up/down state; characters are never read or stored.

Any new permission, entitlement, network API, or persistent key-event storage is a security-sensitive change and must include a written rationale plus tests or scanner coverage.

## Release Security

GitHub Releases produce ad-hoc signed / unsigned artifacts until Developer ID signing and notarization (macOS) or code signing (Windows) are configured.

Release workflow rules:

- Use least-privilege `GITHUB_TOKEN` permissions.
- Do not use `pull_request_target`.
- Do not read repository secrets.
- Keep checkout credentials from persisting in the repository.
- Run `swift test`, `Scripts/security_check.sh`, package verification, and a packaged smoke test before creating release assets.
- Publish `SHA256SUMS` with every release asset.

## Reporting

Please report security vulnerabilities privately via [GitHub Private Vulnerability Reporting](https://github.com/Great-Grace/DDalGGak/security/advisories/new) (or directly to the repository owner if advisories are not yet enabled). Do not publish proof-of-concept key capture, workflow token abuse, or release artifact tampering details before a fix is available.
