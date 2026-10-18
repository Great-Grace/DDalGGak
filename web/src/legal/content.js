import { POLICY_UPDATED, PRICE_USD, SELLER_NAME, SUPPORT_EMAIL } from '../constants'
import { LANGUAGE_CODES } from '../i18n/languages'
import { withFallback } from '../i18n/fallback'

// Policy text for Paddle domain review: names the seller, names Paddle as Merchant of Record,
// and offers a 14-day refund window with no qualifiers.
const contactKo = SUPPORT_EMAIL ? `${SUPPORT_EMAIL} 또는 ` : ''
const contactEn = SUPPORT_EMAIL ? `${SUPPORT_EMAIL} or ` : ''

const BASE_LEGAL = {
  ko: {
    back: '← 딸깍 홈으로',
    updated: `최종 수정일: ${POLICY_UPDATED}`,
    language: '언어',
    terms: {
      title: '이용약관',
      sections: [
        ['판매자', `딸깍(DDalGGak, 이하 "앱")은 ${SELLER_NAME}(이하 "판매자")이 제작·판매합니다.`],
        ['결제와 판매 대행', '주문 처리와 결제는 온라인 리셀러이자 판매 대행자(Merchant of Record)인 Paddle.com이 담당합니다. 결제, 세금, 영수증, 환불은 Paddle을 통해 처리되며 구매 시 Paddle의 구매자 약관(paddle.com/legal/checkout-buyer-terms)이 함께 적용됩니다.'],
        ['상품과 가격', `앱은 ${PRICE_USD}(세금 별도일 수 있음) 1회 결제로 구매하는 macOS·Windows용 소프트웨어입니다. 한 번 구매로 두 버전을 모두 받을 수 있습니다. 구독이 아니며 추가 결제가 없습니다.`],
        ['라이선스', '구매자는 본인이 사용하는 Mac 또는 Windows PC에 앱을 설치해 개인적·상업적 용도로 기간 제한 없이 사용할 수 있습니다. 앱이나 다운로드 파일을 재판매·재배포하거나 다른 사람과 공유할 수 없습니다.'],
        ['지원 환경', 'Mac 버전은 macOS 14 Sonoma 이상, Apple Silicon(M1 이상) Mac에서, Windows 버전은 Windows 10·11 64비트(x64)에서 동작합니다. 앱은 Apple·Microsoft 코드 서명을 받지 않았으므로 첫 실행 시 사용자의 승인이 필요합니다. Mac에서는 소리를 내기 위해 입력 모니터링 권한(일부 환경에서는 손쉬운 사용 권한도)이 필요합니다.'],
        ['업데이트', '새 버전이 나오면 구매 시 사용한 이메일로 안내할 수 있으나, 특정 기능 추가나 업데이트 제공 기간을 보장하지 않습니다. 앱에는 자동 업데이트 기능이 없습니다.'],
        ['환불', '구매 후 14일 이내에는 이유와 관계없이 전액 환불됩니다. 자세한 내용은 환불 정책을 확인하세요.'],
        ['보증의 제한', '앱은 "있는 그대로" 제공됩니다. 관련 법률이 허용하는 범위에서 판매자는 앱 사용으로 발생한 간접적·부수적 손해에 책임을 지지 않으며, 판매자의 책임은 구매자가 지불한 금액을 한도로 합니다. 소비자의 법정 권리는 이 조항으로 제한되지 않습니다.'],
        ['문의', `${contactKo}Paddle 주문 지원(paddle.net)으로 문의해 주세요.`],
      ],
    },
    privacy: {
      title: '개인정보처리방침',
      sections: [
        ['개인정보처리자', `이 방침은 ${SELLER_NAME}이 운영하는 딸깍 웹사이트와 macOS·Windows 앱에 적용됩니다.`],
        ['앱이 처리하는 정보', '앱은 소리를 내기 위해 키가 눌렸다는 신호(키 코드)만 기기 안에서 사용합니다. 입력한 글자, 키 입력 기록, 클립보드, 화면, 창 제목을 저장하거나 전송하지 않습니다. 선택한 스위치·볼륨 같은 설정만 Mac은 ~/Library/Application Support/DDalGGak, Windows는 %APPDATA%\\DDalGGak에 저장됩니다. 앱은 네트워크 통신, 분석, 광고, 오류 보고 기능이 없습니다.'],
        ['웹사이트', '이 웹사이트는 자체 쿠키나 분석 도구를 사용하지 않습니다. 구매 버튼을 누르면 Paddle 결제창(Paddle.js)이 로드되며, Paddle이 결제 처리와 사기 방지를 위해 쿠키를 사용할 수 있습니다. 선택한 언어만 브라우저의 localStorage에 저장됩니다. 웹 폰트는 Google Fonts에서 불러오며, 이 과정에서 Google이 IP 주소 등 접속 정보를 받을 수 있습니다.'],
        ['결제 정보', '결제는 Merchant of Record인 Paddle이 처리합니다. 이름, 이메일, 결제 수단, 국가 등 결제 정보는 Paddle이 수집하고 Paddle 개인정보처리방침(paddle.com/legal/privacy)에 따라 처리합니다. 판매자는 주문 확인과 고객 지원을 위해 Paddle로부터 구매자 이메일과 주문 정보를 받아 호스팅 제공자 Cloudflare의 데이터베이스에 보관하며, 카드 번호는 받지 않습니다. 다운로드 시에는 주문 번호로 Paddle에 결제 완료 여부만 확인하며, 구매한 브라우저에는 다시 받기를 위해 주문 번호가 localStorage에 저장됩니다.'],
        ['이용 목적과 보관', '구매자 이메일과 주문 정보는 주문 확인, 다운로드·업데이트 안내, 고객 지원, 환불 처리, 법적 의무 이행에만 사용하며 판매하지 않습니다. 법령상 보관 의무 기간 동안 보관 후 삭제합니다.'],
        ['이용자의 권리', `개인정보 열람·정정·삭제를 요청하려면 ${contactKo}Paddle 주문 지원(paddle.net)으로 연락해 주세요.`],
      ],
    },
    refund: {
      title: '환불 정책',
      sections: [
        ['14일 환불 보장', '구매 후 14일 이내에는 이유와 관계없이 전액 환불을 요청할 수 있습니다.'],
        ['요청 방법', `Paddle 주문 지원(paddle.net)에서 주문을 찾아 환불을 요청하거나, 결제 영수증 이메일의 링크를 이용하세요.${SUPPORT_EMAIL ? ` ${SUPPORT_EMAIL}로 연락하셔도 됩니다.` : ''}`],
        ['처리', '환불은 Merchant of Record인 Paddle이 원래 결제 수단으로 처리합니다. 카드사·은행에 따라 반영까지 며칠이 걸릴 수 있습니다.'],
        ['14일 이후', '14일이 지난 뒤에도 앱이 지원 환경(macOS 14 이상 Apple Silicon, Windows 10·11 64비트)에서 정상 동작하지 않으면 지원 메일로 알려 주세요. 사안별로 검토합니다.'],
      ],
    },
  },
  en: {
    back: '← Back to DDalGGak',
    updated: `Last updated: ${POLICY_UPDATED}`,
    language: 'Language',
    terms: {
      title: 'Terms of Service',
      sections: [
        ['Seller', `DDalGGak (the "App") is made and sold by ${SELLER_NAME} (the "Seller").`],
        ['Merchant of Record', 'Our order process is conducted by our online reseller Paddle.com. Paddle.com is the Merchant of Record for all our orders. Paddle provides all customer service inquiries and handles returns. Paddle\'s Checkout Buyer Terms (paddle.com/legal/checkout-buyer-terms) also apply to your purchase.'],
        ['Product and price', `The App is software for macOS and Windows sold for a one-time payment of ${PRICE_USD} (taxes may apply); one purchase includes both versions. It is not a subscription and has no further charges.`],
        ['License', 'You may install and use the App on Macs and Windows PCs you use, for personal or commercial purposes, without time limit. You may not resell, redistribute, or share the App or its download.'],
        ['Requirements', 'The Mac version runs on macOS 14 Sonoma or later on Apple Silicon (M1 or later) Macs; the Windows version runs on 64-bit (x64) Windows 10 or 11. The App is not code-signed by Apple or Microsoft, so the first launch requires your approval. On Mac it needs the Input Monitoring permission (on some setups also Accessibility) to play sounds.'],
        ['Updates', 'New versions may be announced to the email used for purchase, but no specific features or update period are guaranteed. The App has no automatic updater.'],
        ['Refunds', 'You can get a full refund for any reason within 14 days of purchase. See the Refund Policy.'],
        ['Disclaimer', 'The App is provided "as is". To the extent permitted by law, the Seller is not liable for indirect or incidental damages, and the Seller\'s total liability is limited to the amount you paid. Nothing here limits your statutory consumer rights.'],
        ['Contact', `Contact ${contactEn}Paddle order support at paddle.net.`],
      ],
    },
    privacy: {
      title: 'Privacy Policy',
      sections: [
        ['Controller', `This policy covers the DDalGGak website and the macOS and Windows apps operated by ${SELLER_NAME}.`],
        ['What the app processes', 'To play sounds, the app uses only the signal that a key was pressed (the key code), on your computer. It does not store or transmit typed characters, keystroke history, clipboard, screen content, or window titles. Only settings such as your selected switch and volume are saved, in ~/Library/Application Support/DDalGGak on Mac or %APPDATA%\\DDalGGak on Windows. The app has no networking, analytics, advertising, or crash reporting.'],
        ['Website', 'This website sets no cookies of its own and uses no analytics. Pressing the buy button loads Paddle checkout (Paddle.js), which may use cookies for payment processing and fraud prevention. Only your language choice is kept in your browser\'s localStorage. Web fonts load from Google Fonts, which may receive connection data such as your IP address.'],
        ['Payments', 'Payments are processed by Paddle, the Merchant of Record. Paddle collects billing details such as name, email, payment method, and country and handles them under its privacy policy (paddle.com/legal/privacy). The Seller receives your email and order details from Paddle for order confirmation and support and keeps them in a database at our hosting provider, Cloudflare; the Seller never receives your card number. When you download, the order ID is checked with Paddle to confirm payment, and the purchasing browser keeps the order ID in localStorage so you can download again.'],
        ['Use and retention', 'Buyer email and order details are used only to confirm orders, announce downloads and updates, provide support, process refunds, and meet legal obligations. They are never sold, and are deleted after any legally required retention period.'],
        ['Your rights', `To access, correct, or delete your data, contact ${contactEn}Paddle order support at paddle.net.`],
      ],
    },
    refund: {
      title: 'Refund Policy',
      sections: [
        ['14-day money-back guarantee', 'You can request a full refund for any reason within 14 days of purchase.'],
        ['How to request', `Find your order at paddle.net and request a refund, or use the link in your receipt email.${SUPPORT_EMAIL ? ` You can also email ${SUPPORT_EMAIL}.` : ''}`],
        ['Processing', 'Refunds are issued by Paddle, the Merchant of Record, to your original payment method. Your bank or card issuer may take a few days to show it.'],
        ['After 14 days', 'If the App stops working on a supported setup (macOS 14+ on Apple Silicon, or 64-bit Windows 10/11) after 14 days, email support and we will review it case by case.'],
      ],
    },
  },
}

// Added languages: src/legal/locales/<code>.js default-exports (ctx) => ({ back, updated, language, notice, terms, privacy, refund })
// in the English shape. `notice` says the English text prevails; missing parts fall back to English.
const LOCALES = import.meta.glob('./locales/*.js', { eager: true, import: 'default' })
const CONTEXT = { seller: SELLER_NAME, price: PRICE_USD, updated: POLICY_UPDATED, supportEmail: SUPPORT_EMAIL }

const build = (code) => {
  if (BASE_LEGAL[code]) return BASE_LEGAL[code]
  const factory = LOCALES[`./locales/${code}.js`]
  const english = { ...BASE_LEGAL.en, notice: 'This translation is provided for convenience. If it differs from the English version, the English version prevails.' }
  return withFallback(typeof factory === 'function' ? factory(CONTEXT) : {}, english)
}

export const BASE_LEGAL_EN = BASE_LEGAL.en
export const LEGAL = Object.fromEntries(LANGUAGE_CODES.map((code) => [code, build(code)]))
