import { EXTRA } from './translationsExtra'
import { GUIDE } from './translationsGuide'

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
      p2: "그래서 만들었습니다. 얇고 밋밋한 노트북 키보드로 글을 쓸 때도, 이어폰이나 스피커를 통해 손끝에서 실제 70g 스프링이 튕기고 PBT 키캡이 바닥을 치는 듯한 쾌감을 전해주는 초경량 맥 앱입니다.",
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
          title: "100% 로컬 동작",
          desc: "15MB 이하의 가벼운 메모리. 키 입력과 설정을 어디에도 전송하지 않으며, 입력한 텍스트를 디스크에 기록하지 않습니다."
        }
      ]
    },
    specs: {
      tag: "ENGINEERING SPECIFICATIONS",
      title: "하드웨어급 기술 사양표",
      subtitle: "마케팅용 미사여구 대신 날것의 엔지니어링 숫자로 투명하게 공개합니다.",
      items: [
        { label: "오디오 샘플링", val: "44.1kHz 16-Bit Studio Uncompressed PCM" },
        { label: "합성 지연시간", val: "0.8ms (macOS CoreAudio 링 버퍼)" },
        { label: "스테레오 패닝", val: "키보드 65% 키코드 기반 5단계 바이노럴 공간 분할" },
        { label: "반복 타건 제어", val: "물리 키 누름 홀드 시 머신건 소리 원천 차단 (HeldKey Tracker)" },
        { label: "메모리 풋프린트", val: "< 15 MB RAM (Idle CPU 0.0%)" },
        { label: "네트워크 통신", val: "0 Byte (키 입력과 설정을 전송하지 않음, 트래커/분석 도구 없음)" },
        { label: "플랫폼 호환성", val: "macOS 14 (Sonoma) 이상 / Apple Silicon(M1 이상) 전용" },
        { label: "라이선스 형태", val: "$2.00 1회 결제 (구독 없음, 새 버전은 구매자에게 이메일 또는 BMC로 안내)" }
      ]
    },
    pricing: {
      tag: "LIFETIME ALUMINUM PASS",
      title: "커피 한 잔 값($2.00)으로 영구 소장",
      subtitle: "구독 유도 없음. 광고 없음. macOS 14 이상 Apple Silicon 전용.",
      price: "$2.00",
      period: "1회 결제 영구 소장",
      badge: "즉시 다운로드",
      features: [
        "macOS 14 (Sonoma) 이상 · Apple Silicon(M1 이상) 전용",
        "4종 정통 스위치 사운드팩 (카일 박스백, 체리 갈축, 체리 적축, 노벨키즈 크림)",
        "스위치 튜너 (볼륨, 피치 지터, 스테레오 패닝 조절)",
        "새 버전은 구매자에게 이메일 또는 BMC로 안내"
      ],
      cta: "Buy Me a Coffee로 $2 구매하기",
      note: "결제 후 Buy Me a Coffee 구매 완료 화면과 이메일에서 zip 파일을 받습니다.",
      guarantee: "결제는 Buy Me a Coffee에서 처리됩니다."
    },
    faq: {
      tag: "NO-BULLSHIT FAQ",
      title: "자주 묻는 질문",
      items: [
        {
          q: "결제하면 파일은 어떻게 받나요?",
          a: "Buy Me a Coffee 결제 후 구매 완료 화면과 이메일로 안내되는 링크에서 DDalGGak zip 파일을 내려받습니다. zip을 풀어 DDalGGak.app을 응용 프로그램 폴더로 옮기세요."
        },
        {
          q: "키보드로 친 비밀번호나 글자가 유출되진 않나요?",
          a: "딸깍은 키가 눌렸다는 신호(키코드)로 소리를 낼 뿐, 입력한 글자를 저장하지 않습니다. 이번 버전은 자동 업데이트도 꺼져 있어, 키 입력과 설정을 포함해 어떤 데이터도 외부로 전송하지 않습니다."
        },
        {
          q: "블루투스 이어폰으로도 쓸 만한가요?",
          a: "물론 작동합니다. 다만 에어팟 등 블루투스 기기 자체의 무선 전송 지연(약 80~120ms)이 존재하므로, 기계식 키보드의 0.8ms 칼박자 반응성을 100% 누리시려면 노트북 내장 스피커나 유선 이어폰을 추천합니다."
        },
        {
          q: "실행이 안 되면?",
          a: "Apple 미서명 앱이라 첫 실행 때 승인이 필요합니다. 상단의 '설치/보안 가이드'를 먼저 확인해 주세요. 그래도 실행되지 않으면 구매 이메일 또는 BMC 메시지로 문의해 주세요. 환불: 구매 후 7일 이내, macOS 14+ Apple Silicon에서 실행되지 않으면 전액 환불합니다."
        }
      ]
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
        { label: "Synth Latency", val: "0.8ms (macOS CoreAudio ring buffer)" },
        { label: "Stereo Spatial", val: "5-Zone Binaural Keycode Panning across stereo field" },
        { label: "Key-Repeat Logic", val: "Physical key-hold repeat suppression (HeldKey Tracker)" },
        { label: "Memory Footprint", val: "< 15 MB RAM (0.0% Idle CPU)" },
        { label: "Network Access", val: "0 Bytes (Keystrokes and settings are never transmitted; no tracking or analytics)" },
        { label: "Compatibility", val: "macOS 14 (Sonoma) or later / Apple Silicon (M1 or later) only" },
        { label: "License Model", val: "$2.00 one-time (no subscription; new versions announced to buyers by email or BMC)" }
      ]
    },
    pricing: {
      tag: "LIFETIME ALUMINUM PASS",
      title: "One Coffee ($2.00). Lifetime Access.",
      subtitle: "No subscriptions. No advertisements. macOS 14+ on Apple Silicon only.",
      price: "$2.00",
      period: "One-Time Purchase",
      badge: "INSTANT DOWNLOAD",
      features: [
        "macOS 14 (Sonoma) or later, Apple Silicon (M1 or later) only",
        "4 Built-in Studio Switch Soundpacks (Box White, MX Brown, MX Red, NK Cream)",
        "Real-time Sound Tuner (Volume, Pitch Jitter, Stereo Width)",
        "New versions announced to buyers by email or BMC"
      ],
      cta: "Get Lifetime License on Buy Me a Coffee ($2)",
      note: "After checkout you get the zip from the Buy Me a Coffee confirmation page and by email.",
      guarantee: "Payment is processed by Buy Me a Coffee."
    },
    faq: {
      tag: "NO-BULLSHIT FAQ",
      title: "Straight Answers to Honest Questions",
      items: [
        {
          q: "How do I download after payment?",
          a: "After paying on Buy Me a Coffee, download the DDalGGak zip from the confirmation page or the link in your email. Unzip it and move DDalGGak.app to the Applications folder."
        },
        {
          q: "Does this log my passwords or what I type?",
          a: "No. DDalGGak only uses key-press signals (keycodes) to trigger audio and does not store what you type. Automatic updates are also turned off in this release, so nothing, including keystrokes and settings, is sent anywhere."
        },
        {
          q: "Does it work well with Bluetooth headphones?",
          a: "Yes, but Bluetooth inherently has a ~80-120ms wireless transmission delay. For the true zero-latency (0.8ms) mechanical sensation, laptop built-in speakers or wired headphones are recommended."
        },
        {
          q: "What if it won't launch?",
          a: "The app is not Apple-signed, so the first launch needs your approval. Check the 'OS Security Guide' at the top first. If it still won't run, contact us via your purchase email or a BMC message. Refund: full refund within 7 days of purchase if it does not run on macOS 14+ Apple Silicon."
        }
      ]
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
    guide: GUIDE[lang].guide,
    pricing: { ...BASE[lang].pricing, ...GUIDE[lang].pricing },
    footer: { ...BASE[lang].footer, ...GUIDE[lang].footer },
    faq: { ...BASE[lang].faq, support: GUIDE[lang].faqSupport },
  }
}

export const TRANSLATIONS = { ko: merge('ko'), en: merge('en') }
