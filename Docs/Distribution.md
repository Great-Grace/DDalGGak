# DDalGGak Distribution Notes

## 판매자용 출시 런북 (Paddle Billing + Cloudflare Pages, 미서명 출시)

이번 출시는 Apple Developer ID 서명·공증 없이(ad-hoc 서명) Apple Silicon 전용 zip으로 배포합니다. 앱에는 자동 업데이트가 없고 네트워크 요청을 보내지 않습니다. 결제·세금·영수증·환불은 Merchant of Record인 Paddle이 처리합니다.

Paddle Billing은 파일을 대신 전달하지 않으므로, 결제 완료 화면의 다운로드 버튼이 `/api/download?txn=txn_…`(Cloudflare Pages Function)을 호출하고, 함수가 Paddle API로 거래가 `paid`/`completed`이며 DDalGGak 가격인지 확인한 뒤에만 zip을 내려줍니다. zip 파일 경로(`/releases/…`)는 직접 접근하면 404입니다.

### 1. 앱 패키징

1. 검증: `swift test`, `Scripts/security_check.sh`, `Scripts/test_release_scripts.sh`
2. 버전 지정 패키징: `DDALGGAK_VERSION=1.0.0 bash Scripts/package_app.sh` → `dist/DDalGGak-1.0.0-macos-arm64.zip`
3. `dist/DDalGGak.app/Contents/MacOS/DDalGGak --smoke` → `missingSounds=0`, exit 0 확인
4. 다른 Mac 또는 새 사용자 계정에서 `Docs/Install.md`를 처음부터 따라 해 봅니다.

### 2. Paddle Billing 설정

1. Catalog → Products: `DDalGGak`(pro_…), 가격 USD 2.00 one-time(pri_…).
2. Developer tools → Authentication:
   - **client-side token**(sandbox `test_…`, live `live_…`): 공개 값. `web/.env.production.local`의 `VITE_PADDLE_CLIENT_TOKEN`.
   - **API key**(`pdl_sdbx_apikey_…` / `pdl_live_apikey_…`), 권한 `transaction.read`만: 비밀 값. Cloudflare에만 넣고 채팅·저장소에 두지 않습니다.
3. Checkout settings → 기본 결제 링크(Default payment link)와 도메인 승인에 배포 도메인을 등록합니다. 승인 심사는 HTTPS 공개 사이트의 `/terms/`, `/privacy/`, `/refund/`, 가격을 확인합니다.
4. 로컬 결제 시험: `web/.env.sandbox.local`(sandbox 토큰·가격) → `cd web && npm run dev:sandbox` → 테스트 카드 `4242 4242 4242 4242`. 출시 값은 `web/.env.production.local`(live 가격 `pri_01ktn7…`).
5. sandbox와 live는 계정·ID·토큰이 모두 다릅니다. live 전환 시 상품/가격을 live 계정에 다시 만들고 값 4개(토큰, 가격 ID, API 키, `PADDLE_PRICE_ID`)를 모두 바꿉니다.

### 3. 웹 배포 (Cloudflare Pages 직접 업로드, 무료)

zip을 git에 넣지 않기 위해 로컬에서 빌드해 업로드합니다. 무료 플랜에서 상업적 사용이 허용되고 Functions도 포함됩니다(Vercel Hobby는 비상업 용도 전용, GitHub Pages는 비공개 저장소에서 유료).

1. 최초 1회: `cd web && npx wrangler login`
2. `web/.env.production.local`에 `VITE_PADDLE_CLIENT_TOKEN`, `VITE_PADDLE_PRICE_ID`, `VITE_SELLER_NAME`, `VITE_SUPPORT_EMAIL` 입력(git 무시됨, 형식은 `web/.env.example`).
3. Pages 프로젝트 `ddalggak` → Settings → Variables and Secrets(Production/Preview 각각):
   - `PADDLE_API_KEY`(Secret), `PADDLE_PRICE_ID`, `DOWNLOAD_FILE=DDalGGak-1.0.0-macos-arm64.zip`
4. 배포: `npm run deploy -- 1.0.0` (sandbox 토큰으로 미리보기: `ALLOW_SANDBOX=1 npm run deploy -- 1.0.0 --branch preview`)
   - `build:release`가 공개 값 누락이나 sandbox 토큰의 프로덕션 배포를 막습니다.
5. 배포 후 확인: `/`, `/terms/`, `/privacy/`, `/refund/` 200, `/releases/<zip>` 404, `/api/download?txn=txn_00000000000000000000000000` 404.

### 3-1. 결제 웹훅 → D1 기록

`/api/paddle-webhook`이 Paddle SDK `webhooks.unmarshal`로 서명을 검증한 뒤 `transaction.completed`, `customer.created/updated`를 D1(`purchases`, `customers`)에 upsert합니다. 다운로드는 D1 기록을 먼저 보고, 웹훅이 아직 도착하지 않았으면 Paddle API로 확인합니다.

1. D1 `ddalggak`(3a6b6aa0-…, 2026-10-17 생성)에 `web/migrations/`를 적용: `cd web && cf d1 migrations apply <DB UUID>`
2. Pages 프로젝트 → Settings → Bindings: D1 `DB` → `ddalggak` (Production)
3. Paddle → Developer tools → Notifications에 `https://<pages 도메인>/api/paddle-webhook` 목적지 추가(위 3개 이벤트). 서명 secret을 Pages Secret `PADDLE_NOTIFICATION_WEBHOOK_SECRET`에 넣습니다(API 키와 다른 값).
4. 서명 검증 실패·설정 누락은 500을 돌려 Paddle이 재시도합니다. 처리하지 않는 이벤트는 200으로 무시합니다.
5. 알림 목적지, 상품·가격, 고객·거래 기록은 운영 데이터입니다. 정리 목적으로 삭제하지 않습니다.

### 3-2. Windows 버전 (같은 구매로 다운로드)

Windows 앱은 `windows/`(.NET 10 WPF, 자체 포함 단일 exe ≈175 MB, zip ≈72 MB)이며 녹음·번역은 Mac과 같은 파일(`Sources/DDalGGakMac/Resources/Sounds`, `Localizations/`)을 씁니다. zip이 Pages 파일 한도(25 MiB)를 넘으므로 비공개 R2 버킷 `ddalggak-releases`(r2.dev 공개 꺼짐)에 두고, `/api/download?txn=…&os=windows`가 결제 확인 후 R2 바인딩 `RELEASES`로 내려줍니다.

1. 검증: `windows/`는 push 시 Windows CI(`.github/workflows/windows.yml`)가 테스트 → 패키징 → `--smoke` → `--selftest`(실제 창 캡처, SendInput 키 주입, VB-CABLE 가상 장치 루프백 지연·메모리 측정)를 실행. 리포트와 스크린샷은 artifact `DDalGGak-windows-selftest`.
2. 출시: `Scripts/release_windows.sh 1.1.0` → CI에서 버전 빌드 → 체크섬 확인 → R2 업로드.
3. `web/wrangler.toml`의 `WINDOWS_DOWNLOAD_FILE`(production·preview)을 새 zip 이름으로 바꾸고 `npm run deploy -- <mac 버전>`.
4. 확인: `/api/download?txn=<실거래>&os=windows` 200 `application/zip`, 잘못된 os 400.
5. 한계: 실제 PC에서 소리·체감 지연 미확인(CI 가상 장치 기준 키→엔진 ≈45–50 ms, 앱 처리분 2–6 ms). SmartScreen 경고(서명 없음).

### 4. 결제→실행 최종 점검 (sandbox)

1. 미리보기 URL에서 구매 → Paddle 테스트 카드로 결제 → 완료 화면에 다운로드 버튼과 주문 번호가 뜨는지 확인.
2. 다운로드 → 설치 → 첫 실행 승인 → 입력 모니터링 → 타이핑 시 소리.
3. 새로고침 후 가격 섹션의 `다시 다운로드`가 동작하는지 확인.
4. Paddle 대시보드에서 sandbox 거래 환불까지 한 번 처리.
5. live 값으로 교체 후 실제 $2 결제 1회 → 본인 환불로 마무리.

### 알려진 한계

- 환불된 거래도 다운로드는 계속 가능합니다(Paddle에서 거래 상태는 completed로 유지되고 환불은 별도 adjustment). $2 상품이라 감수합니다.
- 다른 기기에서 다시 받으려면 주문 번호가 필요합니다. 지원 메일로 받은 주문 번호는 `/api/download?txn=<주문 번호>` 링크로 보내 주면 됩니다.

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
