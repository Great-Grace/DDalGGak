# Project Context Checkpoint

## 1. Project Identity & Objective
- 프로젝트명: DDalGGak (딸깍)
- 핵심 목적: 일반 키보드 및 랩탑 타이핑 시 실제 하이엔드 기계식 키보드의 타건음을 초저지연(0.8ms)으로 실시간 재생하는 오디오 엔진 및 고품질 웹 쇼케이스
- 사용자/타깃: macOS & Windows 타이핑 애호가, 커스텀 키보드 마니아, 생산성 향상을 원하는 개발자/작가
- 가격 모델: $2.00 1회 결제 평생 라이선스. 결제는 Paddle Billing(Paddle.js v2, MoR) 오버레이. 파일은 Paddle이 전달하지 않으므로 Cloudflare Pages Function `/api/download?txn=`이 Paddle API로 결제 확인 후 zip 스트리밍 (2026-10-16 BMC→Billing 전환). sandbox 가격 pri_01ktn7ychhbc7ye6zc9vgsc639
- 웹 호스팅: Cloudflare Pages 직접 업로드(`npm run deploy -- <ver>`, zip은 git 밖). 런북: Docs/Distribution.md
- 함수 로컬 e2e: `wrangler pages dev dist --binding PADDLE_API_BASE=<stub>` 로 Paddle API 대체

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
