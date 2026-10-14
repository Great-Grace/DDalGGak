import { EXTRA } from './translationsExtra'

const BASE = {
  ko: {
    common: {
      langToggle: "EN",
      langAria: "영어로 언어 전환",
      guideBtn: "설치/보안 가이드",
      navLabel: "주요 메뉴",
      keyboardLabel: "가상 키보드",
      switchGroupLabel: "스위치 음향 프로필 선택",
      resetLabel: "타건 기록 초기화",
      closeLabel: "닫기",
    },
    nav: {
      brand: "딸깍",
      subBrand: "DDalGGak",
      model: "MK-II AUDIO DESK",
      desk: "타건 데스크",
      story: "만든 이유",
      specs: "하드웨어 사양",
      pricing: "2달러 소장",
      buyNow: "$2 평생 라이선스",
    },
    hero: {
      badge: "● LIVE AUDIO CORE // 44.1kHz 16-BIT PCM",
      titleLine1: "노트북 키보드가",
      titleLine2: "심심해서 만들었습니다.",
      subtitle: "카페나 사무실에서 얇은 펜타그래프를 칠 때마다, 집에 두고 온 묵직한 커스텀 키보드가 그립지 않으셨나요? 2달러로 내장 스피커와 이어폰에 조약돌 굴러가는 찰진 소리를 불어넣으세요.",
      ctaPrimary: "커피 한 잔 값($2)으로 평생 소장",
      ctaSecondary: "데스크에서 바로 타건해보기",
      hint: "아래 키보드를 직접 클릭하거나, 실제 키보드로 아무 글자나 타이핑해보세요.",
    },
    desk: {
      chassisTitle: "DD-65 CUSTOM AUDIO WORKSTATION",
      serial: "SERIES 2026 // NATIVE COREAUDIO",
      switchModuleLabel: "스위치 음향 프로필",
      modeLaptop: "깡통 랩탑 펜타그래프",
      modeCream: "노벨키즈 크림 (풀윤활 폼떡)",
      modeBoxWhite: "카일 박스백 (크리스피 클릭)",
      modeBrown: "체리 갈축 (클래식 넌클릭)",
      modeRed: "체리 적축 (리니어 바닥타)",
      typingPrompt: "여기에 아무 말이나 쳐보세요. 손끝에 착 감기는 소리가 들립니다...",
      statWpm: "타속 (WPM)",
      statStrokes: "타건 횟수",
      statLatency: "합성 지연",
      statMode: "엔진 상태",
      activeEngine: "0.8ms 버퍼 직결",
      repeatBlocked: "머신건 반복 차단 ON",
    },
    story: {
      tag: "THE MANIFESTO",
      heading: "40만원짜리 쇳덩이 키보드를 카페에 들고 갈 수는 없으니까.",
      p1: "우리는 기계식 키보드의 그 묵직한 울림을 사랑합니다. 하지만 2kg에 육박하는 알루미늄 키보드를 매일 가방에 넣고 다닐 수도 없고, 조용한 사무실이나 카페에서 시끄럽게 두드릴 수도 없습니다.",
      p2: "그래서 만들었습니다. 얇고 밋밋한 노트북 키보드로 글을 쓸 때도, 이어폰이나 스피커를 통해 손끝에서 실제 70g 스프링이 튕기고 PBT 키캡이 바닥을 치는 듯한 쾌감을 전해주는 초경량 맥/윈도우 앱입니다.",
      quote: "“무거운 일렉트론도, 매달 돈 나가는 구독제도 없습니다. 그냥 한 번 사두고 평생 쓰는 작은 기쁨입니다.”",
      points: [
        {
          num: "01",
          title: "귀로 먼저 느껴지는 손맛",
          desc: "단순히 녹음본을 틀어주는 게 아닙니다. 누를 때마다 미세하게 달라지는 타격 각도와 스테레오 입체 공간 음향으로 뇌를 속입니다."
        },
        {
          num: "02",
          title: "체감 지연율 제로 (0.8ms)",
          desc: "손가락이 키에 닿는 순간 소리가 즉시 귀에 꽂힙니다. OS 커널 레벨의 네이티브 오디오 버퍼로 밀림 현상을 완전히 없앴습니다."
        },
        {
          num: "03",
          title: "100% 로컬 & 배터리 무영향",
          desc: "15MB 이하의 깃털 같은 메모리. 인터넷 통신 권한 자체가 없으며 키 입력 텍스트를 디스크에 단 1바이트도 기록하지 않습니다."
        }
      ]
    },
    specs: {
      tag: "ENGINEERING SPECIFICATIONS",
      title: "하드웨어급 기술 사양표",
      subtitle: "마케팅용 미사여구 대신 날것의 엔지니어링 숫자로 투명하게 공개합니다.",
      items: [
        { label: "오디오 샘플링", val: "44.1kHz 16-Bit Studio Uncompressed PCM" },
        { label: "합성 지연시간", val: "0.8ms (macOS CoreAudio / Win WASAPI Ring Buffer)" },
        { label: "스테레오 패닝", val: "키보드 65% 키코드 기반 5단계 바이노럴 공간 분할" },
        { label: "반복 타건 제어", val: "물리 키 누름 홀드 시 머신건 소리 원천 차단 (HeldKey Tracker)" },
        { label: "메모리 풋프린트", val: "< 15 MB RAM (Idle CPU 0.0%)" },
        { label: "네트워크 통신", val: "0 Byte (오프라인 전용, 트래커/분석 도구 전무)" },
        { label: "플랫폼 호환성", val: "macOS 12+ (Apple Silicon & Intel) / Windows 10 & 11" },
        { label: "사운드팩 확장성", val: "ZIP 기반 무제한 사용자 커스텀 사운드팩 불러오기 지원" },
        { label: "라이선스 형태", val: "$2.00 영구 소장 (추가 구독료 없음, 평생 업데이트)" }
      ]
    },
    pricing: {
      tag: "LIFETIME ALUMINUM PASS",
      title: "커피 한 잔 값($2.00)으로 영구 소장",
      subtitle: "구독 유도 없음. 광고 없음. 맥과 윈도우 둘 다 사용 가능.",
      price: "$2.00",
      period: "1회 결제 영구 소장",
      badge: "즉시 다운로드",
      features: [
        "macOS Universal (Apple Silicon M1~M4 & Intel)",
        "Windows 10 / 11 64-bit 지원",
        "4종 정통 스위치 사운드팩 (카일 박스백, 체리 갈축, 체리 적축, 노벨키즈 크림)",
        "무제한 커스텀 사운드팩 (.zip) 불러오기",
        "스위치 튜너 (볼륨, 피치 지터, 스테레오 패닝 조절)",
        "향후 추가되는 모든 사운드팩 평생 무료 업데이트"
      ],
      cta: "Buy Me a Coffee로 $2 구매하기",
      note: "결제 완료 즉시 화면에 다운로드 버튼이 뜨며, 입력하신 이메일로도 영구 다운로드 링크가 자동 발송됩니다.",
      guarantee: "Apple Pay, Google Pay, 신용카드, PayPal 100% 안전 결제 지원"
    },
    faq: {
      tag: "NO-BULLSHIT FAQ",
      title: "자주 묻는 질문",
      items: [
        {
          q: "결제하면 파일은 어떻게 받나요?",
          a: "결제 완료 즉시 브라우저 화면에 'Download Now' 버튼이 노출되며, 결제창에 적으신 이메일로도 다운로드 링크가 담긴 영수증이 1초 만에 전송됩니다."
        },
        {
          q: "키보드로 친 비밀번호나 글자가 유출되진 않나요?",
          a: "절대 없습니다. 딸깍은 키보드가 '눌렸다'는 가상 하드웨어 신호만 받아 소리를 낼 뿐, 글자 자체를 읽지 않습니다. 앱 자체에 인터넷 통신 모듈이 전혀 없어 외부 전송이 물리적으로 불가능합니다."
        },
        {
          q: "블루투스 이어폰으로도 쓸 만한가요?",
          a: "물론 작동합니다. 다만 에어팟 등 블루투스 기기 자체의 무선 전송 지연(약 80~120ms)이 존재하므로, 기계식 키보드의 0.8ms 칼박자 반응성을 100% 누리시려면 노트북 내장 스피커나 유선 이어폰을 추천합니다."
        },
        {
          q: "직접 녹음한 소리도 넣을 수 있나요?",
          a: "네. 앱 메뉴에서 '커스텀 사운드팩 불러오기'를 누르고 원하는 WAV/MP3 파일이 든 ZIP을 넣으면 바로 새로운 키보드 소리로 변신합니다."
        }
      ]
    },
    guide: {
      title: "처음 실행할 때 보안 경고가 뜨나요?",
      subtitle: "연간 수십만 원의 Apple/Microsoft 개발자 인증서 비용을 아껴 단 2달러에 판매하기 위함입니다. 악성코드가 아니니 안심하고 아래 방법으로 1회만 열어주세요.",
      macTitle: "macOS 게이트키퍼 해제",
      macStep: "다운로드한 'DDalGGak.app'을 우클릭(또는 Control+클릭) 후 [열기]를 누르고 팝업에서 [열기]를 한 번 더 클릭합니다.",
      winTitle: "Windows 스마트스크린 해제",
      winStep: "파란색 PC 보호 창이 뜨면 [추가 정보]를 누른 뒤 우측 하단의 [실행]을 클릭합니다.",
      closeBtn: "닫기"
    },
    footer: {
      copy: "© 2026 딸깍 (DDalGGak). 키보드를 좋아하는 사람들을 위해 정성껏 만들었습니다.",
      buyLink: "Buy Me a Coffee에서 $2 구매"
    }
  },
  en: {
    common: {
      langToggle: "KO",
      langAria: "Switch language to Korean",
      guideBtn: "OS Security Guide",
      navLabel: "Main menu",
      keyboardLabel: "Virtual keyboard",
      switchGroupLabel: "Select switch sound profile",
      resetLabel: "Reset typing stats",
      closeLabel: "Close",
    },
    nav: {
      brand: "DDalGGak",
      subBrand: "딸깍",
      model: "MK-II AUDIO DESK",
      desk: "The Desk",
      story: "Why It Exists",
      specs: "Hardware Specs",
      pricing: "Get It ($2)",
      buyNow: "Get Lifetime License $2",
    },
    hero: {
      badge: "● LIVE AUDIO CORE // 44.1kHz 16-BIT PCM",
      titleLine1: "Your laptop keyboard",
      titleLine2: "is painfully boring.",
      subtitle: "Miss the deep, marbly thock of your custom mechanical board while typing on flat laptop keys? For two bucks, turn your built-in speakers or headphones into a tactile acoustic powerhouse.",
      ctaPrimary: "Get Lifetime Access for $2",
      ctaSecondary: "Try the Desk Below",
      hint: "Click the keys below or start typing freely on your real keyboard right now.",
    },
    desk: {
      chassisTitle: "DD-65 CUSTOM AUDIO WORKSTATION",
      serial: "SERIES 2026 // NATIVE COREAUDIO",
      switchModuleLabel: "SWITCH ACOUSTIC PROFILE",
      modeLaptop: "Stock Laptop Scissor",
      modeCream: "NovelKeys Cream (Lubed Thock)",
      modeBoxWhite: "Kailh Box White (Crispy Click)",
      modeBrown: "Cherry MX Brown (Classic Tactile)",
      modeRed: "Cherry MX Red (Smooth Linear)",
      typingPrompt: "Type anything here. Hear the solid bottom-out clack...",
      statWpm: "WPM SPEED",
      statStrokes: "TOTAL STROKES",
      statLatency: "SYNTH LATENCY",
      statMode: "CORE STATE",
      activeEngine: "0.8ms Direct Buffer",
      repeatBlocked: "Machine-Gun Repeat Blocked",
    },
    story: {
      tag: "THE MANIFESTO",
      heading: "You can't bring a 4-pound brass clacker into an open office.",
      p1: "We adore custom mechanical keyboards. But lugging a heavy aluminum board into a quiet cafe or a shared library is ridiculous — and your coworkers will probably hate you.",
      p2: "So we built DDalGGak. It's a featherlight native micro-app that injects the exact mechanical sensation — the tactile leaf snap, lubed POM stem friction, and deep bottom-out thud — directly into your ears as you type on any laptop keyboard.",
      quote: "“No 500MB Electron wrapper. No monthly subscription. Just a tiny, honest 15MB native instrument you keep forever.”",
      points: [
        {
          num: "01",
          title: "Acoustic realism that tricks your brain",
          desc: "Not a static soundboard. Real studio-recorded 44.1kHz WAV pools with organic micro-pitch jitter and binaural stereo panning based on key position."
        },
        {
          num: "02",
          title: "Sub-millisecond speed (0.8ms)",
          desc: "Audio fires the precise microsecond your finger touches the key cap. Powered by macOS CoreAudio and low-latency ring buffers."
        },
        {
          num: "03",
          title: "100% Offline & Zero Battery Drain",
          desc: "Under 15MB RAM footprint. Zero network sockets. Your keystrokes never leave your volatile RAM, ever."
        }
      ]
    },
    specs: {
      tag: "ENGINEERING SPECIFICATIONS",
      title: "Hardware-Grade Technical Specs",
      subtitle: "No marketing fluff. Just raw, verifiable engineering numbers.",
      items: [
        { label: "Audio Sampling", val: "44.1kHz 16-Bit Studio Uncompressed PCM" },
        { label: "Synth Latency", val: "0.8ms (macOS CoreAudio / Win WASAPI Ring Buffer)" },
        { label: "Stereo Spatial", val: "5-Zone Binaural Keycode Panning across stereo field" },
        { label: "Key-Repeat Logic", val: "Physical key-hold repeat suppression (HeldKey Tracker)" },
        { label: "Memory Footprint", val: "< 15 MB RAM (0.0% Idle CPU)" },
        { label: "Network Access", val: "0 Bytes (Fully offline, zero tracking or analytics)" },
        { label: "Compatibility", val: "macOS 12+ (Apple Silicon & Intel) / Windows 10 & 11" },
        { label: "Extensibility", val: "Unlimited custom ZIP soundpack import support" },
        { label: "License Model", val: "$2.00 Lifetime Access (No recurring subscriptions)" }
      ]
    },
    pricing: {
      tag: "LIFETIME ALUMINUM PASS",
      title: "One Coffee ($2.00). Lifetime Access.",
      subtitle: "No subscriptions. No advertisements. Works on both Mac and Windows.",
      price: "$2.00",
      period: "One-Time Purchase",
      badge: "INSTANT DOWNLOAD",
      features: [
        "macOS Universal Binary (Apple Silicon M1~M4 & Intel)",
        "Windows 10 / 11 64-bit Standalone App",
        "4 Built-in Studio Switch Soundpacks (Box White, MX Brown, MX Red, NK Cream)",
        "Unlimited custom soundpack (.zip) loader",
        "Real-time Sound Tuner (Volume, Pitch Jitter, Stereo Width)",
        "All future switch soundpack additions included free"
      ],
      cta: "Get Lifetime License on Buy Me a Coffee ($2)",
      note: "Download button appears immediately after checkout, and a permanent download link is emailed to you instantly.",
      guarantee: "100% Secure Checkout via Apple Pay, Google Pay, Credit Card, PayPal"
    },
    faq: {
      tag: "NO-BULLSHIT FAQ",
      title: "Straight Answers to Honest Questions",
      items: [
        {
          q: "How do I download after payment?",
          a: "Buy Me a Coffee immediately shows a direct 'Download Now' button on screen. You also receive an automatic receipt with your permanent download link via email in seconds."
        },
        {
          q: "Does this log my passwords or what I type?",
          a: "Never. DDalGGak only receives raw virtual keycodes to trigger audio. It has zero network permissions, stores zero keystroke text on disk, and runs 100% offline."
        },
        {
          q: "Does it work well with Bluetooth headphones?",
          a: "Yes, but Bluetooth inherently has a ~80-120ms wireless transmission delay. For the true zero-latency (0.8ms) mechanical sensation, laptop built-in speakers or wired headphones are recommended."
        },
        {
          q: "Can I use my own recorded keyboard sounds?",
          a: "Yes! Click 'Import Custom Soundpack' in the app menu to load any standard ZIP soundpack with unlimited switch profiles."
        }
      ]
    },
    guide: {
      title: "First time security warning?",
      subtitle: "We skip expensive annual $100+/yr corporate certificates to keep the price at just $2. Follow these quick one-time steps:",
      macTitle: "macOS Gatekeeper",
      macStep: "Right-click (or Control+Click) 'DDalGGak.app', click [Open], and click [Open] again on the confirmation prompt.",
      winTitle: "Windows SmartScreen",
      winStep: "When the blue window appears, click [More info], then click [Run anyway].",
      closeBtn: "Close"
    },
    footer: {
      copy: "© 2026 DDalGGak (딸깍). Crafted with pride for people who love the sound of typing.",
      buyLink: "Buy on Buy Me a Coffee ($2)"
    }
  }
}

const merge = (lang) => {
  const e = EXTRA[lang]
  return {
    ...BASE[lang],
    desk: { ...BASE[lang].desk, ...e.desk },
    specs: { ...BASE[lang].specs, ...e.specs },
  }
}

export const TRANSLATIONS = { ko: merge('ko'), en: merge('en') }
