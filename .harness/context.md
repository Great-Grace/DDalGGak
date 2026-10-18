# Project Context Checkpoint

## 1. Project Identity & Objective
- 프로젝트명: DDalGGak (딸깍)
- 핵심 목적: 일반 키보드 및 랩탑 타이핑 시 실제 하이엔드 기계식 키보드의 타건음을 초저지연(0.8ms)으로 실시간 재생하는 오디오 엔진 및 고품질 웹 쇼케이스
- 사용자/타깃: macOS & Windows 타이핑 애호가, 커스텀 키보드 마니아, 생산성 향상을 원하는 개발자/작가
- 가격 모델: $2.00 1회 결제 평생 라이선스. 결제는 Paddle Billing(Paddle.js v2, MoR) 오버레이. 파일은 Paddle이 전달하지 않으므로 Cloudflare Pages Function `/api/download?txn=`이 Paddle API로 결제 확인 후 zip 스트리밍 (2026-10-16 BMC→Billing 전환). live 가격 pri_01ktn7ychhbc7ye6zc9vgsc639, sandbox 가격 pri_01m509p0bm5wxpq7tsjbhvjcq8. live 승인 도메인 ddalggak-azr.pages.dev(2026-10-18 승인)
- 웹 호스팅: Cloudflare Pages 직접 업로드(`npm run deploy -- <ver>`, zip은 git 밖). 런북: Docs/Distribution.md
- 함수 로컬 e2e: `wrangler pages dev dist --binding PADDLE_API_BASE=<stub>` 로 Paddle API 대체
- 웹훅: `/api/paddle-webhook`(SDK unmarshal) → D1 `ddalggak` 3a6b6aa0-0310-4798-9837-fc01b74234f5 (`purchases`, `customers`, 마이그레이션 적용됨 2026-10-17). Pages 바인딩 `DB`, Secret `PADDLE_NOTIFICATION_WEBHOOK_SECRET` 필요
- Paddle live 알림 목적지 ntfset_01ktn9sx8ap4t71f2m5xfm2s6t → https://ddalggak-azr.pages.dev/api/paddle-webhook (2026-10-18 수정, 아래 참고). 운영 인프라, 삭제 금지
- Pages 프로젝트 `ddalggak` → https://ddalggak-azr.pages.dev (ddalggak.pages.dev 아님). 바인딩·공개 vars는 `web/wrangler.toml`(production D1 `ddalggak`, preview D1 `ddalggak-preview` 1b6fc1ba-…). `cf pages create/edit`의 deployment-configs-* 플래그는 limits/placement까지 강제해 사용 불가
- 2026-10-18 첫 production 배포 1cef96f2(커밋 2e5d66f). live 클라이언트 토큰 ctkn_01ktne0d…가 `.env.production.local`에 없어서 셸 환경변수로 주입해 빌드함
- Paddle MCP(live)는 읽기만 됨. notificationSettings.create는 권한 거부(2026-10-18). sandbox MCP는 쓰기 가능
- sandbox 목적지 ntfset_01m559y3bzavajf050v37221wa → https://preview.ddalggak-azr.pages.dev/api/paddle-webhook (traffic all), secret은 preview Pages Secret에 저장. preview 배포: `ALLOW_SANDBOX=1 VITE_PADDLE_CLIENT_TOKEN=test_… VITE_PADDLE_PRICE_ID=pri_01m509… npm run deploy -- 1.0.0 --branch preview`
- sandbox MCP도 simulations.create·transactions.list 권한 거부 → 조회는 preview용 sandbox API 키로 curl. sandbox 기본 결제 링크 = preview 주소(2026-10-18 사용자 설정)
- 2026-10-18 sandbox E2E 통과: txn_01m55bqp4s… completed → 웹훅 3건 200 → preview D1 기록 → 다운로드 200 zip(1069470B 일치). 거절 카드 txn_01m55bw0z3… ready/declined → 다운로드 402
- 2026-10-18 live: 기존 목적지 ntfset_01ktn9…를 사용자가 Cloudflare URL+3개 이벤트로 수정(Vercel은 더 이상 웹훅 못 받음). production Secret 2개 입력, 재배포 bc042e72. sandbox 목적지 ntfset_01m559y3…는 사용자 승인 후 preview URL로 복구. `.env.production.local`에 live 토큰 입력 완료(이제 `npm run deploy -- 1.0.0`만으로 배포)
- 웹훅은 Paddle `/ips`(키에 맞는 호스트) 허용 IP만 받음(커밋 20b6440). live 계정 검증 completed, live 가격 $2.00 USD(KR/DE/JP/GB 세금 포함 총액 $2.00)

## 2. Audio Engine Overhaul & Switch Assets
- 스튜디오 실물 녹음 기반 무손실 기계식 스위치 사운드팩 구축 완료:
  - Blue (Clicky): Kailh Box White (크리스프한 클릭바 스냅, 키별 6개 라운드로빈 + 스페이스바 + 엔터 + 모디파이어)
  - Brown (Tactile): Cherry MX Brown PBT (부드러운 넌클릭 걸림과 PBT 키캡 하우징 공명)
  - Red (Linear): Cherry MX Red PBT (매끄러운 리니어 바닥 타격음 및 스템 슬라이더 질감)
  - Deep Thock (Lubed Thock): NovelKeys Cream (윤활 스위치 특유의 묵직하고 깊은 폼떡/로우피치 타건음)
- 네이티브 macOS: `AVAudioEngineKeySoundPlayer`가 번들된 44.1kHz 16-bit PCM WAV 버퍼를 직접 로드하여 0-decode latency로 재생.
- 웹 쇼케이스: Web Audio API 기반 오디오 버퍼 프리로드 및 스테레오 패닝(-0.22 ~ +0.22) + 60fps 오실로스코프 연동.

## 3. Verification & Build Commands
- macOS: `swift test` (BypassSandbox) → 50 tests 통과 (2026-10-16)
- 체크: `Scripts/security_check.sh`, `Scripts/test_release_scripts.sh`, `Scripts/verify_ui_simplicity.sh`
- 패키징: `DDALGGAK_VERSION=x.y.z bash Scripts/package_app.sh` → `dist/DDalGGak.app`, zip, SHA256SUMS (Sparkle 없음)
- 스모크: `dist/DDalGGak.app/Contents/MacOS/DDalGGak --smoke` → `missingSounds=0`이어야 함(번들 사운드 누락 시 exit 5)
- UI 렌더: `--qa-window --qa-render-path <png>` + `Scripts/verify_dark_render.sh <png>`
- 웹: `cd web && npm run lint && npm test && npm run build`; 배포는 `npm run build:release`(Paddle ID·판매자명·지원메일 없으면 실패)
- 실측(2026-10-16): play() 예약 p95 0.009ms, 출력 노드 지연 1.4ms, 메모리 footprint 41MB(창 모드)

## 4. 1.1.0 출시 (2026-10-18)
- Mac 1.1.0(9개 언어, zip sha256 178a7487…) + Windows 1.1.0 첫 출시(.NET 10 WPF 자체 포함, zip 72,476,823B sha256 e063daa9…, R2 `ddalggak-releases`). production 배포 ab18c9e7, 실거래 주문 번호로 두 OS 다운로드 200·해시 일치 확인
- 웹 9개 언어(ko en ja zh es de fr hi ar, ar은 RTL·가격 U+2066 격리), Gemini 번역 → Claude 교차 검증. 약관에 Windows·Cloudflare 보관 반영
- Windows 검증은 CI 전용(실기기 미확인): `--selftest`가 화면 캡처·SendInput 훅·VB-CABLE 루프백 지연(키→엔진 ≈45–50ms, 앱 처리 2–6ms)·메모리(private ≈39MB) 측정. 출시는 `Scripts/release_windows.sh <ver>`
- Mac smoke의 p95ScheduleMs=10은 FixedClock 고정값(실측 아님)

## 5. 남은 일 (2026-10-18 기준)
- Windows 실기기 확인(소리·체감 지연·SmartScreen 안내), 번역 원어민 검수 없음
- sandbox API 키가 채팅에 노출됨 → 교체 권장
- 마케팅 추적 제안(미착수, 사용자 보류): Cloudflare Web Analytics, UTM→Paddle customData→D1, 웹훅 판매 알림(Discord/Telegram), 처리방침 9개 언어 갱신
- 로컬 `vite preview --port 4174`가 떠 있음(시작 주체 불명, 공개 아님)
