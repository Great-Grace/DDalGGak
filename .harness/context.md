# Project Context Checkpoint

## 1. Project Identity & Objective
- 프로젝트명: DDalGGak (딸깍)
- 핵심 목적: 일반 키보드 및 랩탑 타이핑 시 실제 하이엔드 기계식 키보드의 타건음을 초저지연(0.8ms)으로 실시간 재생하는 오디오 엔진 및 고품질 웹 쇼케이스
- 사용자/타깃: macOS & Windows 타이핑 애호가, 커스텀 키보드 마니아, 생산성 향상을 원하는 개발자/작가
- 가격 모델: $2.00 1회 결제 평생 라이선스 (Buy Me a Coffee 디지털 상품 자동 발송 연동)

## 2. Audio Engine Overhaul & Switch Assets
- 스튜디오 실물 녹음 기반 무손실 기계식 스위치 사운드팩 구축 완료:
  - Blue (Clicky): Kailh Box White (크리스프한 클릭바 스냅, 키별 6개 라운드로빈 + 스페이스바 + 엔터 + 모디파이어)
  - Brown (Tactile): Cherry MX Brown PBT (부드러운 넌클릭 걸림과 PBT 키캡 하우징 공명)
  - Red (Linear): Cherry MX Red PBT (매끄러운 리니어 바닥 타격음 및 스템 슬라이더 질감)
  - Deep Thock (Lubed Thock): NovelKeys Cream (윤활 스위치 특유의 묵직하고 깊은 폼떡/로우피치 타건음)
- 네이티브 macOS: `AVAudioEngineKeySoundPlayer`가 번들된 44.1kHz 16-bit PCM WAV 버퍼를 직접 로드하여 0-decode latency로 재생.
- 웹 쇼케이스: Web Audio API 기반 오디오 버퍼 프리로드 및 스테레오 패닝(-0.22 ~ +0.22) + 60fps 오실로스코프 연동.

## 3. Verification & Build Commands
- 빌드/테스트 검증:
  - macOS 전체 유닛 테스트: `swift test` (BypassSandbox: true 권장) -> 35/35 테스트 100% 통과
  - 앱 번들 패키징: `bash Scripts/package_app.sh` -> `dist/DDalGGak.app` (Resources/Sounds 포함)
  - 바이너리 스모크 테스트: `./dist/DDalGGak.app/Contents/MacOS/DDalGGak --smoke` -> 정상 통과
  - 웹 프로덕션 빌드: `cd web && npm run build` -> `web/dist` 정상 번들링 완료 (1.54s)
