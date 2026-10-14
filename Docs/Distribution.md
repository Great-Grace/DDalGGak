# DDalGGak Distribution Notes

## 판매자용: Buy Me a Coffee(BMC) 업로드 절차 (미서명 출시)

이번 출시는 Apple Developer ID 서명·공증 없이(ad-hoc 서명) Apple Silicon 전용 zip으로 배포합니다. 자동 업데이트(Sparkle)는 비활성화되어 앱이 네트워크 요청을 보내지 않습니다.

1. 릴리스 전 검증: `swift test`, `Scripts/security_check.sh`.
2. 버전 지정 패키징: `DDALGGAK_VERSION=1.0.0 bash Scripts/package_app.sh`
   - 결과: `dist/DDalGGak-1.0.0-macos-arm64.zip`, `dist/SHA256SUMS`
3. 검증: `dist/DDalGGak.app/Contents/MacOS/DDalGGak --smoke`, `plutil -p dist/DDalGGak.app/Contents/Info.plist`에 `SUFeedURL`이 없는지 확인.
4. BMC 상품 편집 화면에서 zip 파일을 상품 첨부 파일(디지털 다운로드)로 업로드합니다. 새 버전은 같은 상품의 첨부를 교체하거나 새 파일을 추가하고, 기존 구매자에게 이메일 또는 BMC 메시지로 안내합니다.
5. 상품 설명에 반드시 기재: "macOS 14+ / Apple Silicon 전용, Apple 미서명 앱(첫 실행 시 승인 필요), 환불 조건".
6. 다운로드한 첨부 파일로 새 Mac 사용자 계정 또는 다른 Mac에서 `Docs/Install.md` 절차를 한 번 직접 따라 해 봅니다.
7. 웹 배포 시 `VITE_BUY_URL`, `VITE_SUPPORT_EMAIL`(지원 이메일, 설정하지 않으면 지원 링크가 숨겨짐)을 지정합니다.

---

## Background: Developer ID and notarization (future)

DDalGGak is a local macOS utility. Before paid Apple Developer Program access is available, the project can produce local test artifacts, but it cannot produce a normal public macOS release that Gatekeeper recognizes as Developer ID signed and notarized.

## Public Distribution Requires Paid Apple Membership

Apple's outside-the-Mac-App-Store path is Developer ID signing plus notarization. Apple says Developer ID distribution requires membership in the Apple Developer Program or Apple Developer Enterprise Program:

- [Developer ID](https://developer.apple.com/support/developer-id/)
- [Signing your apps for Gatekeeper with Developer ID](https://developer.apple.com/developer-id/)
- [Developer ID certificate glossary](https://developer.apple.com/help/glossary/developer-id-certificate/)

The practical implication is simple: a public download of DDalGGak should not be advertised as production-ready until it is signed with Developer ID and notarized by Apple. Gatekeeper uses the Developer ID signature and notarization ticket to help verify that downloaded software is from a trusted developer and has not been tampered with.

## Free Account Limitation

A free Apple developer account is useful for installing Xcode, reading documentation, using forums, filing feedback, and testing apps on your own devices. Apple describes app distribution, TestFlight, advanced services, and worldwide release as Apple Developer Program membership benefits:

- [Apple Developer Program](https://developer.apple.com/programs/)
- [Choosing a Membership](https://developer.apple.com/support/compare-memberships/)
- [About your Apple Developer account](https://developer.apple.com/help/account/basics/about-your-developer-account/)

For DDalGGak, the free-account boundary is:

- Allowed: local development builds, SwiftPM tests, local app-bundle packaging, and personal testing.
- Not enough: Developer ID certificates, notarized public downloads, App Store Connect distribution, or broad external release.

## Private Source Installation

For personal or private testing, install from source and build on the target Mac:

```sh
swift test
Scripts/security_check.sh
Scripts/package_app.sh
cp -R dist/DDalGGak.app /Applications/
open /Applications/DDalGGak.app
```

See [Install.md](Install.md) for the full permission and update flow.

## Pre-Distribution Package Path

Until paid Developer ID signing is available, DDalGGak should ship only as a private pre-distribution artifact:

1. Build the app bundle locally from the SwiftPM/Xcode project.
2. Use Xcode's "Copy App" style export for an unsigned macOS app when a local unsigned build is needed.
3. Prefer ad-hoc signing for local QA when macOS identity tracking matters:

   ```bash
   codesign --force --deep --sign - DDalGGak.app
   ```

4. Label the artifact as local testing only.
5. Do not claim notarization, Developer ID signing, or Gatekeeper-friendly public distribution.

Apple's Xcode distribution guide lists Developer ID as the macOS outside-the-store distribution path and also lists "Copy App" for distributing a macOS app without code signing:

- [Distributing your app for beta testing and releases](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases/)

Apple's code-signing technote also notes that ad-hoc signed code is the Xcode "Sign to Run Locally" shape and does not provide durable public identity:

- [TN3127: Inside Code Signing: Requirements](https://developer.apple.com/documentation/technotes/tn3127-inside-code-signing-requirements)

## Release Checklist

Before a public DDalGGak release, require:

- Paid Apple Developer Program or Enterprise Program membership.
- Developer ID Application certificate.
- Hardened Runtime where required by the notarization workflow.
- Notarization submission and successful ticket stapling for the release artifact.
- A privacy note that matches `Docs/Privacy.md`.
