# DDalGGak Distribution Notes

## 판매자용 출시 런북 (Paddle Classic + Cloudflare Pages, 미서명 출시)

이번 출시는 Apple Developer ID 서명·공증 없이(ad-hoc 서명) Apple Silicon 전용 zip으로 배포합니다. 앱에는 자동 업데이트가 없고 네트워크 요청을 보내지 않습니다. 결제·세금·영수증·환불은 Merchant of Record인 Paddle이 처리합니다.

### 1. 앱 패키징

1. 검증: `swift test`, `Scripts/security_check.sh`, `Scripts/test_release_scripts.sh`
2. 버전 지정 패키징: `DDALGGAK_VERSION=1.0.0 bash Scripts/package_app.sh`
   - 결과: `dist/DDalGGak-1.0.0-macos-arm64.zip`, `dist/SHA256SUMS`
3. `dist/DDalGGak.app/Contents/MacOS/DDalGGak --smoke` → `missingSounds=0`, exit 0 확인
4. 다른 Mac 또는 새 사용자 계정에서 zip을 받아 `Docs/Install.md`를 처음부터 따라 해 봅니다(첫 실행 승인 → 권한 2개 → 소리).

### 2. Paddle Classic 상품 설정 (Seller Dashboard)

1. Catalog → Products → 새 One-off Product `DDalGGak`, 가격 USD 2.00.
2. Fulfillment: **Download** 선택 → zip 업로드(또는 다운로드 URL 지정). Paddle이 결제 직후 구매자에게 다운로드 링크 메일을 보냅니다. Paddle이 호스팅하는 파일 링크는 주문별로 인증되지 않으므로 링크가 공유될 수 있다는 점은 감수합니다($2 상품).
3. 상품 ID와 Developer Tools → Authentication의 Vendor ID를 확인합니다. 이 두 값은 페이지에 노출되는 공개 값입니다. API 키는 웹에 쓰지 않습니다.
4. Checkout 설정의 승인 도메인(Domain approval)에 배포 도메인을 등록하고 심사를 요청합니다. 심사는 HTTPS로 공개된 사이트에서 이용약관(`/terms/`)·개인정보처리방침(`/privacy/`)·환불 정책(`/refund/`)·가격을 확인합니다.
5. 새 버전: 같은 상품의 파일을 교체하고, 기존 구매자에게는 Paddle 주문 목록의 이메일로 안내합니다.

### 3. 웹 배포 (Cloudflare Pages, 무료)

무료 플랜에서 상업적 사용이 허용되고 대역폭 제한이 없어 Cloudflare Pages를 기본으로 합니다(Vercel Hobby는 비상업 용도 전용, GitHub Pages는 비공개 저장소에서 유료).

1. Cloudflare 대시보드 → Workers & Pages → Create → Pages → GitHub 저장소 `Great-Grace/DDalGGak` 연결.
2. Build 설정: Root directory `web`, Build command `npm ci && npm run build:release`, Output directory `dist`, 환경변수 `NODE_VERSION=22`.
3. 환경변수(Production): `web/.env.example`의 `VITE_PADDLE_VENDOR_ID`, `VITE_PADDLE_PRODUCT_ID`, `VITE_SELLER_NAME`(법적 이름), `VITE_SUPPORT_EMAIL`. 하나라도 비어 있으면 `build:release`가 실패해 잘못된 배포를 막습니다.
4. Preview 환경에서는 Paddle Sandbox 계정 ID와 `VITE_PADDLE_ENV=sandbox`, `ALLOW_SANDBOX=1`로 결제 흐름을 먼저 시험합니다.
5. 배포 후 `/`, `/terms/`, `/privacy/`, `/refund/`가 200으로 열리는지, 구매 버튼이 Paddle 결제창을 여는지 확인합니다. 응답 헤더는 `web/public/_headers`에 있습니다.

### 4. 결제→실행 최종 점검

1. Sandbox에서 결제 → 결제창을 닫으면 사이트에 "구매 완료 + 설치 가이드"가 뜨는지 확인.
2. Paddle 다운로드 메일 수신 → zip 다운로드 → 설치 → 첫 실행 승인 → 권한 → 타이핑 시 소리.
3. Paddle 대시보드에서 sandbox 주문 환불 처리까지 한 번 실행.
4. Live 값으로 교체 후 실제 $2 결제 1회 → 본인 환불로 마무리.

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
