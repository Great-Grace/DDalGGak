import { EXTRA } from './translationsExtra'
import { GUIDE } from './translationsGuide'
import { LANGUAGE_CODES } from './i18n/languages'
import { withFallback } from './i18n/fallback'

const BASE = {
  ko: {
    common: {
      langAria: "언어 선택",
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
          title: "누르는 즉시 (재생 예약 0.8ms 미만)",
          desc: "미리 메모리에 올려 둔 녹음을 운영체제 오디오 엔진(macOS CoreAudio, Windows WASAPI)으로 바로 재생해 빠르게 쳐도 소리가 밀리지 않습니다. macOS에서는 키 입력부터 재생 예약까지 0.8ms 미만입니다."
        },
        {
          num: "03",
          title: "100% 로컬 동작",
          desc: "50MB 미만의 가벼운 네이티브 앱. 키 입력과 설정을 어디에도 전송하지 않으며, 입력한 텍스트를 디스크에 기록하지 않습니다."
        }
      ]
    },
    specs: {
      tag: "ENGINEERING SPECIFICATIONS",
      title: "하드웨어급 기술 사양표",
      subtitle: "마케팅용 미사여구 대신 날것의 엔지니어링 숫자로 투명하게 공개합니다.",
      items: [
        { label: "오디오 샘플링", val: "44.1kHz 16-Bit Studio Uncompressed PCM" },
        { label: "재생 예약 지연 (macOS)", val: "0.8ms 미만 (키 입력 → CoreAudio 재생 예약, 출력 장치 지연 별도)" },
        { label: "스테레오 패닝", val: "키보드 65% 키코드 기반 5단계 바이노럴 공간 분할" },
        { label: "반복 타건 제어", val: "물리 키 누름 홀드 시 머신건 소리 원천 차단 (HeldKey Tracker)" },
        { label: "메모리 풋프린트", val: "< 50 MB (대기 중 CPU 약 0%)" },
        { label: "네트워크 통신", val: "0 Byte (키 입력과 설정을 전송하지 않음, 트래커/분석 도구 없음)" },
        { label: "플랫폼 호환성", val: "macOS 14 (Sonoma) 이상 · Apple Silicon(M1 이상) / Windows 10·11 (64비트, x64)" },
        { label: "라이선스 형태", val: "$2.00 1회 결제 (구독 없음, 새 버전은 구매 이메일로 안내)" }
      ]
    },
    pricing: {
      tag: "LIFETIME ALUMINUM PASS",
      title: "커피 한 잔 값($2.00)으로 영구 소장",
      subtitle: "구독 유도 없음. 광고 없음. 한 번 사면 Mac과 Windows 모두 사용.",
      price: "$2.00",
      period: "1회 결제 영구 소장",
      badge: "결제 즉시 다운로드",
      features: [
        "Mac(macOS 14 이상, Apple Silicon)과 Windows 10·11(64비트) 모두 포함",
        "4종 정통 스위치 사운드팩 (카일 박스백, 체리 갈축, 체리 적축, 노벨키즈 크림)",
        "볼륨 · 변화(피치/음량 지터) 조절, 키 위치별 스테레오 패닝",
        "14일 이내 이유 불문 전액 환불"
      ],
      cta: "$2 결제하고 바로 받기",
      ctaLoading: "결제창 여는 중…",
      ctaUnavailable: "결제 준비 중",
      ctaError: "결제창을 불러오지 못했습니다. 광고 차단기를 끄거나 잠시 후 다시 시도해 주세요.",
      note: "결제는 Paddle이 처리하며, 결제가 끝나면 이 페이지에서 바로 zip을 내려받습니다.",
      alreadyBought: "이미 구매하셨나요?",
      downloadAgain: "다시 다운로드:",
      guarantee: "14일 환불 보장"
    },
    faq: {
      tag: "NO-BULLSHIT FAQ",
      title: "자주 묻는 질문",
      items: [
        {
          q: "결제하면 파일은 어떻게 받나요?",
          a: "결제가 끝나면 이 페이지에 다운로드 버튼이 바로 나타납니다(영수증은 Paddle이 이메일로 보냅니다). Mac은 zip을 풀어 DDalGGak.app을 응용 프로그램 폴더로 옮기고, Windows는 zip을 풀어 DDalGGak.exe를 실행한 뒤 '설치/보안 가이드'를 따르세요. 같은 브라우저에서는 가격 섹션의 '다시 다운로드'로 언제든 다시 받을 수 있고, 다른 기기라면 주문 번호를 지원 메일로 보내 주세요."
        },
        {
          q: "키보드로 친 비밀번호나 글자가 유출되진 않나요?",
          a: "딸깍은 키가 눌렸다는 신호(키코드)로 소리를 낼 뿐, 입력한 글자를 저장하지 않습니다. 이번 버전은 자동 업데이트도 꺼져 있어, 키 입력과 설정을 포함해 어떤 데이터도 외부로 전송하지 않습니다."
        },
        {
          q: "블루투스 이어폰으로도 쓸 만한가요?",
          a: "물론 작동합니다. 다만 에어팟 등 블루투스 기기 자체의 무선 전송 지연(약 80~120ms)이 존재하므로, 가장 즉각적인 반응을 원하시면 노트북 내장 스피커나 유선 이어폰을 추천합니다."
        },
        {
          q: "실행이 안 되면?",
          a: "코드 서명을 받지 않은 앱이라 첫 실행 때 승인이 필요합니다. Mac은 소리가 나려면 '입력 모니터링' 권한(일부 Mac은 '손쉬운 사용'도)이 필요하고, Windows는 추가 권한이 필요 없습니다. 상단의 '설치/보안 가이드'를 따라 해 보시고, 그래도 안 되면 지원 메일로 알려 주세요. 구매 후 14일 이내라면 이유와 관계없이 전액 환불됩니다(환불 정책 참고)."
        }
      ]
    },
    footer: {
      copy: "© 2026 딸깍 (DDalGGak). 키보드를 좋아하는 사람들을 위해 정성껏 만들었습니다.",
      buyLink: "$2 구매하기",
      terms: "이용약관",
      privacy: "개인정보처리방침",
      refund: "환불 정책",
      legalLabel: "약관 및 정책",
      mor: "주문 처리와 결제는 온라인 리셀러이자 판매 대행자(Merchant of Record)인 Paddle.com이 담당하며, 고객 서비스 문의와 환불도 Paddle을 통해 처리됩니다."
    }
  },
  en: {
    common: {
      langAria: "Language",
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
      quote: "“No 500MB Electron wrapper. No monthly subscription. Just a small, honest native instrument you keep forever.”",
      points: [
        {
          num: "01",
          title: "Acoustic realism that tricks your brain",
          desc: "Not a static soundboard. Real studio-recorded 44.1kHz WAV pools with organic micro-pitch jitter and binaural stereo panning based on key position."
        },
        {
          num: "02",
          title: "Instant response (under 0.8ms to schedule)",
          desc: "Pre-loaded recordings play straight through the system audio engine (CoreAudio on macOS, WASAPI on Windows), so fast typing never lags behind. On macOS, key press to scheduled playback takes under 0.8ms."
        },
        {
          num: "03",
          title: "100% Offline & Light on Battery",
          desc: "Native app under 50MB of memory. Zero network sockets. Your keystrokes never leave your volatile RAM, ever."
        }
      ]
    },
    specs: {
      tag: "ENGINEERING SPECIFICATIONS",
      title: "Hardware-Grade Technical Specs",
      subtitle: "No marketing fluff. Just raw, verifiable engineering numbers.",
      items: [
        { label: "Audio Sampling", val: "44.1kHz 16-Bit Studio Uncompressed PCM" },
        { label: "Scheduling Latency (macOS)", val: "Under 0.8ms (key press → CoreAudio playback scheduled; output device latency extra)" },
        { label: "Stereo Spatial", val: "5-Zone Binaural Keycode Panning across stereo field" },
        { label: "Key-Repeat Logic", val: "Physical key-hold repeat suppression (HeldKey Tracker)" },
        { label: "Memory Footprint", val: "< 50 MB (≈0% idle CPU)" },
        { label: "Network Access", val: "0 Bytes (Keystrokes and settings are never transmitted; no tracking or analytics)" },
        { label: "Compatibility", val: "macOS 14 (Sonoma) or later on Apple Silicon (M1 or later) / Windows 10 or 11 (64-bit, x64)" },
        { label: "License Model", val: "$2.00 one-time (no subscription; new versions announced by purchase email)" }
      ]
    },
    pricing: {
      tag: "LIFETIME ALUMINUM PASS",
      title: "One Coffee ($2.00). Lifetime Access.",
      subtitle: "No subscriptions. No advertisements. One purchase covers Mac and Windows.",
      price: "$2.00",
      period: "One-Time Purchase",
      badge: "INSTANT DOWNLOAD",
      features: [
        "Mac (macOS 14+, Apple Silicon) and Windows 10/11 (64-bit) both included",
        "4 Built-in Studio Switch Soundpacks (Box White, MX Brown, MX Red, NK Cream)",
        "Volume and variation (pitch/level jitter) controls, per-key stereo panning",
        "14-day no-questions-asked refund"
      ],
      cta: "Buy for $2 and download",
      ctaLoading: "Opening checkout…",
      ctaUnavailable: "Checkout coming soon",
      ctaError: "Couldn't load checkout. Disable your ad blocker or try again in a moment.",
      note: "Payment is handled by Paddle. The zip downloads right here as soon as checkout completes.",
      alreadyBought: "Already bought?",
      downloadAgain: "Download again:",
      guarantee: "14-day money-back guarantee"
    },
    faq: {
      tag: "NO-BULLSHIT FAQ",
      title: "Straight Answers to Honest Questions",
      items: [
        {
          q: "How do I download after payment?",
          a: "A download button appears on this page as soon as checkout completes (Paddle emails your receipt). On Mac, unzip it and move DDalGGak.app to the Applications folder; on Windows, unzip it and run DDalGGak.exe. Then follow the 'OS Security Guide'. In the same browser you can download again from the pricing section; on another device, email support with your order ID."
        },
        {
          q: "Does this log my passwords or what I type?",
          a: "No. DDalGGak only uses key-press signals (keycodes) to trigger audio and does not store what you type. Automatic updates are also turned off in this release, so nothing, including keystrokes and settings, is sent anywhere."
        },
        {
          q: "Does it work well with Bluetooth headphones?",
          a: "Yes, but Bluetooth inherently has a ~80-120ms wireless transmission delay. For the most immediate response, laptop built-in speakers or wired headphones are recommended."
        },
        {
          q: "What if it won't launch?",
          a: "The app is not code-signed, so the first launch needs your approval. On Mac, sound also requires the Input Monitoring permission (some Macs also ask for Accessibility); Windows needs no extra permission. Follow the 'OS Security Guide' at the top; if it still doesn't work, email support. Within 14 days of purchase you can get a full refund for any reason (see the Refund Policy)."
        }
      ]
    },
    footer: {
      copy: "© 2026 DDalGGak (딸깍). Crafted with pride for people who love the sound of typing.",
      buyLink: "Buy for $2",
      terms: "Terms",
      privacy: "Privacy",
      refund: "Refunds",
      legalLabel: "Legal",
      mor: "Our order process is conducted by our online reseller Paddle.com. Paddle.com is the Merchant of Record for all our orders. Paddle provides all customer service inquiries and handles returns."
    }
  }
}

// Added languages live in src/i18n/locales/<code>.js as { base, extra, guide } with the same shape
// as the English objects above. Anything missing or malformed falls back to English.
const LOCALES = import.meta.glob('./i18n/locales/*.js', { eager: true, import: 'default' })

const sources = (lang) => {
  if (BASE[lang]) return { base: BASE[lang], extra: EXTRA[lang], guide: GUIDE[lang] }
  const locale = LOCALES[`./i18n/locales/${lang}.js`] ?? {}
  return {
    base: withFallback(locale.base, BASE.en),
    extra: withFallback(locale.extra, EXTRA.en),
    guide: withFallback(locale.guide, GUIDE.en),
  }
}

const merge = (lang) => {
  const { base, extra: e, guide } = sources(lang)
  return {
    ...base,
    desk: { ...base.desk, ...e.desk },
    specs: { ...base.specs, ...e.specs },
    guide: guide.guide,
    pricing: { ...base.pricing, ...guide.pricing },
    footer: { ...base.footer, ...guide.footer },
    faq: { ...base.faq, support: guide.faqSupport },
  }
}

export const SOURCE_EN = { base: BASE.en, extra: EXTRA.en, guide: GUIDE.en }
export const TRANSLATIONS = Object.fromEntries(LANGUAGE_CODES.map((code) => [code, merge(code)]))
