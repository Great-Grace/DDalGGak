# Mistake Catalog & Failure Prevention

## [2026-10-14] Pure Sine Wave Low-Frequency Electronic Drum Sound (TR-808 Kick Effect)
- **원인:** 기계식 키보드의 'Thock'이나 타건음을 75Hz~120Hz 대역의 순수 사인파(Sine wave) 감쇄 함수로 합성하여, 사용자가 타건할 때 물리적 기계식 스위치가 아닌 TR-808 전자드럼 베이스 킥 소리로 인식되는 치명적 음향 왜곡 발생.
- **무효했던 시도 (Discarded):** 순수 사인파 기반 주파수 조절만으로는 물리적 스위치의 접점 transient, 키캡 공동 공명음(Housing resonance), 스템 마찰 질감을 재현할 수 없음.
- **검증된 해결책 (Verified Fix):** 실제 스튜디오에서 녹음된 무손실 기계식 스위치 오디오 샘플(Kailh Box White, Cherry MX Brown, Cherry MX Red, NK Cream)을 44.1kHz 16-bit WAV(macOS) 및 MP3(Web)로 에셋화하여 번들링하고, `AVAudioEngineKeySoundPlayer` 및 Web Audio API에 라운드 로빈 버퍼 풀로 직결. 절차적 합성 폴백 역시 808 킥 대역을 전면 배제하고 600Hz~1800Hz 스위치 타격 대역으로 재튜닝.
- **재발 방지 수칙:** 키보드 타건음 음향 설계 시 150Hz 미만의 순수 사인파 감쇄음은 절대로 단독 베이스로 사용하지 말 것(전자드럼 킥으로 들림). 반드시 실제 물리 스위치의 스튜디오 레코딩 에셋을 1차 소스로 사용할 것.

## [2026-10-14] Static Audio Buffer Machine-Gun Effect
- **원인:** `AVAudioEngineKeySoundPlayer`가 초기화 시 프로필당 단 1개의 정적 PCM 버퍼만 생성하여 동일한 파형이 매 타건마다 반복 재생되어 기계적이고 인위적인 피로감 유발.
- **무효했던 시도 (Discarded):** 타건 이벤트 발생 시마다 런타임에 즉각 파형을 합성하려 할 경우, 빠른 타이핑 시 CPU 부하 및 오디오 지연 스파이크 발생 위험.
- **검증된 해결책 (Verified Fix):** 앱 시작 시 프로필 및 키 카테고리(스페이스바, 엔터, 모디파이어, 일반키)별로 6개씩 미세 지터(Jitter)가 적용된 버퍼를 사전 웜업(Pre-warm)하고 라운드 로빈 순환 포인터로 무지연 재생.
- **재발 방지 수칙:** 타건음 오디오 엔진 구현 시 단일 버퍼 재사용 금지. 물리적 키캡 크기(스페이스바 공명) 및 키보드 좌우 위치에 따른 스테레오 패닝 필수 적용.

## [2026-10-14] Sandbox Clang Module Cache Permission
- **원인:** Swift Package Manager가 테스트 및 릴리스 빌드 시 시스템 `/var/folders`의 clang 모듈 캐시 디렉터리에 쓰기를 시도하는데, 표준 샌드박스 정책에서 격리되어 `Operation not permitted` 발생.
- **검증된 해결책 (Verified Fix):** `swift test` 및 `package_app.sh` 실행 시 `BypassSandbox: true` 플래그를 사용하여 네이티브 컴파일러 툴체인 완주.

## [2026-10-15] 한글 본문 단어 중간 줄바꿈 & 한글에 mono 글꼴
- **원인:** 기본 `word-break: normal`로 모바일에서 "묵/직한"처럼 단어가 쪼개지고, 한글 버튼·라벨에 mono + 넓은 tracking을 써 가독성 저하.
- **검증된 해결책:** body에 `word-break: keep-all; overflow-wrap: anywhere`. mono는 영문·수치 기술 라벨에만.
- **재발 방지 수칙:** 웹 UI 변경 후 390px 모바일 캡처(iframe 래퍼, `.harness/runs/*/mw*.html`)로 한글 줄바꿈을 반드시 확인.

## [2026-10-15] 랜딩 문구가 실제 제품보다 앞서감 (허위 표기)
- **원인:** 웹이 Windows 지원, Universal(Intel), macOS 12+, 사운드팩 불러오기, 자동 업데이트를 약속했으나 코드·빌드에는 없었음. 결제 제품에서는 환불·신뢰 문제.
- **검증된 해결책:** 문구를 `codesign/spctl/lipo/Package.swift/plutil`과 소스 grep 결과에 맞춰 정정, 미구현 기능 삭제.
- **재발 방지 수칙:** 출시 전 "웹 약속 ↔ 빌드 산출물" 대조 점검을 반드시 수행. 새 기능 문구는 구현·검증 후에만 추가.

## [2026-10-16] 결제 수단·기능을 코드만 보고 가정
- **원인:** 웹·문서가 BMC 결제를 전제했지만 실제 사용자는 Paddle 사용 중이었음. 앱의 Variation 슬라이더는 저장만 되고 재생에 미반영, Tuner 버튼은 URL 스킴 미등록으로 패키지 앱에서 열리지 않았는데 결제 카드는 "튜너"를 약속.
- **검증된 해결책:** 결제 제공자는 사용자에게 확인 후 Paddle Classic으로 교체. 죽은 컨트롤은 실제 구현(PlaybackVariation + varispeed) 또는 제거. 사양 수치는 실측값으로 교체.
- **재발 방지 수칙:** 출시 점검 시 (1) 결제 링크가 실제로 열리는지 사람에게 확인(BMC 등은 봇에 404), (2) UI 컨트롤마다 상태가 재생 경로에 닿는지 grep, (3) 웹 수치는 측정 출력으로만 쓴다.

## [2026-10-16] 권한을 한꺼번에 요구해 사용자가 막힘
- **원인:** 듣기 전용 CGEventTap인데 손쉬운 사용+입력 모니터링 둘 다 확인될 때까지 탭 생성을 시도하지 않아, 입력 모니터링만 켠 사용자는 무엇이 빠졌는지 모른 채 대기.
- **검증된 해결책:** 입력 모니터링만으로 탭을 먼저 시도, 실패 시에만 손쉬운 사용 요청, 패널에 권한별 ✓/✗ + 해당 설정 창 열기. 소유자 Mac에서 소리 확인.
- **재발 방지 수칙:** ad-hoc 재빌드는 TCC 허용을 무효화하므로, 재설치 테스트 때 목록에서 `−`로 지우고 다시 허용하도록 안내할 것.

## [2026-10-18] 패키징이 이전 출시 zip을 삭제
- **원인:** `package_app.sh`가 `dist/DDalGGak-*-macos-arm64.zip`을 전부 지워, 테스트 빌드(0.0.0-l10n) 한 번에 배포용 1.0.0 zip이 사라짐. `deploy.sh`는 이 zip이 있어야 재배포 가능.
- **검증된 해결책:** 삭제 대상을 이번 버전 zip(`$ZIP_PATH`)으로 한정. 1.0.0 zip은 production `/api/download`로 실거래 주문 번호를 써서 원본(1069470B, CFBundleShortVersionString 1.0.0)을 복구.
- **재발 방지 수칙:** 빌드 스크립트의 와일드카드 `rm`은 출시 산출물을 지우지 않는지 확인. 테스트 패키징은 임시 버전명으로 하고 실행 전 `ls dist/*.zip`을 본다.

## 2026-10-18 위임 셸이 stdin 대기로 17시간 남음
- 증상: agy 위임 명령 끝의 `cat >> /dev/null`이 입력을 기다리며 셸이 종료되지 않음(작업 자체는 완료).
- 원인: 위임 명령에 의미 없는 stdin 읽기 명령을 넣음.
- 교훈: 위임 셸에는 stdin을 읽는 명령을 넣지 않고, 세션 종료 전 `ps`로 남은 프로세스를 확인한다.
