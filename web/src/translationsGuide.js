// Unsigned-app guide + support strings (kept separate so translations.js stays under 300 lines)
export const GUIDE = {
  ko: {
    guide: {
      title: "처음 실행할 때 승인이 필요합니다",
      subtitle: "딸깍은 Apple·Microsoft 코드 서명을 받지 않은 앱입니다. 그래서 첫 실행 때 운영체제가 경고를 띄우며, 아래에서 내 컴퓨터에 맞는 순서대로 한 번만 승인하면 이후에는 묻지 않습니다.",
      macTitle: "macOS 15 Sequoia 이상",
      mac15: [
        "DDalGGak.app을 '응용 프로그램' 폴더로 옮기고 실행합니다. 경고가 뜨면 [완료]를 누릅니다.",
        "시스템 설정 → 개인정보 보호 및 보안으로 이동합니다.",
        "아래쪽 보안 항목에서 'DDalGGak이(가) 차단되었습니다' 옆의 [그래도 열기]를 누르고 암호 또는 Touch ID로 확인합니다.",
        "앱을 다시 열고 나오는 창에서 [열기]를 누릅니다."
      ],
      mac14Title: "macOS 14 Sonoma",
      mac14: "DDalGGak.app을 우클릭(또는 Control+클릭) → [열기] → 팝업에서 [열기]를 한 번 더 누릅니다.",
      advTitle: "고급 사용자용 (터미널)",
      advDesc: "아래 명령으로 격리 속성을 제거하면 경고 없이 열립니다.",
      cmd: "xattr -dr com.apple.quarantine /Applications/DDalGGak.app",
      permTitle: "소리가 나게 하려면: 입력 모니터링 허용",
      perm: [
        "메뉴 막대의 키보드 아이콘을 누르고 [Check permission]을 누르면 설정 화면이 열립니다.",
        "시스템 설정 → 개인정보 보호 및 보안 → '입력 모니터링'에서 DDalGGak을 켭니다. 앱이 '손쉬운 사용'도 요청하면 같은 방법으로 켭니다.",
        "잠시 후 자동으로 소리가 납니다. 나지 않으면 앱을 종료 후 다시 엽니다."
      ],
      purchasedTitle: "구매해 주셔서 감사합니다!",
      purchasedBody: "아래에서 내 컴퓨터용 zip을 내려받아 풀고, 이어지는 순서대로 설치하세요. 한 번 구매로 Mac용과 Windows용을 모두 받을 수 있습니다. 이 브라우저에서는 가격 섹션에서 언제든 다시 받을 수 있고, 다른 기기에서 받으려면 아래 주문 번호를 지원 메일로 보내 주세요.",
      downloadBtn: "Mac용 다운로드 (.zip)",
      downloadWinBtn: "Windows용 다운로드 (.zip)",
      winTitle: "Windows 10 / 11",
      win: [
        "zip을 풀고 DDalGGak.exe를 원하는 폴더(예: 문서)에 둡니다.",
        "DDalGGak.exe를 실행합니다. 'Windows의 PC 보호' 창이 뜨면 [추가 정보] → [실행]을 누릅니다.",
        "추가 권한 없이 바로 소리가 납니다. 창을 닫아도 알림 영역(트레이)에서 계속 실행되며, 종료하려면 트레이 아이콘을 마우스 오른쪽 버튼으로 클릭하세요."
      ],
      orderLabel: "주문 번호:",
      closeBtn: "닫기"
    },
    pricing: {
      unsignedNote: "코드 서명 없는 앱: 첫 실행 시 승인이 필요합니다.",
      unsignedLink: "안내 보기"
    },
    footer: { support: "지원 문의" },
    faqSupport: "지원 문의하기"
  },
  en: {
    guide: {
      title: "First launch needs your approval",
      subtitle: "DDalGGak is not code-signed by Apple or Microsoft, so your system shows a warning the first time. Approve it once with the steps for your computer below and it will not ask again.",
      macTitle: "macOS 15 Sequoia or later",
      mac15: [
        "Move DDalGGak.app to the Applications folder and open it. When the warning appears, click [Done].",
        "Open System Settings → Privacy & Security.",
        "In the Security section, click [Open Anyway] next to \"DDalGGak was blocked\", then confirm with your password or Touch ID.",
        "Open the app again and click [Open] in the dialog."
      ],
      mac14Title: "macOS 14 Sonoma",
      mac14: "Right-click (or Control+click) DDalGGak.app → [Open] → click [Open] again in the dialog.",
      advTitle: "Advanced users (Terminal)",
      advDesc: "Remove the quarantine attribute and the app opens without the warning.",
      cmd: "xattr -dr com.apple.quarantine /Applications/DDalGGak.app",
      permTitle: "To hear sounds: allow Input Monitoring",
      perm: [
        "Click the keyboard icon in the menu bar, then [Check permission] to open System Settings.",
        "In Privacy & Security → Input Monitoring, turn on DDalGGak. If the app also asks for Accessibility, turn that on the same way.",
        "Sounds start automatically in a moment. If not, quit and reopen the app."
      ],
      purchasedTitle: "Thanks for your purchase!",
      purchasedBody: "Download the zip for your computer below, unzip it, and follow the steps that follow. One purchase includes both the Mac and Windows versions. You can download again anytime from the pricing section in this browser; for another device, email support with the order ID below.",
      downloadBtn: "Download for Mac (.zip)",
      downloadWinBtn: "Download for Windows (.zip)",
      winTitle: "Windows 10 / 11",
      win: [
        "Unzip the download and put DDalGGak.exe in any folder you like (for example, Documents).",
        "Run DDalGGak.exe. If \"Windows protected your PC\" appears, click [More info] → [Run anyway].",
        "No extra permission is needed: sounds start right away. Closing the window keeps DDalGGak running in the notification area; right-click its tray icon to quit."
      ],
      orderLabel: "Order ID:",
      closeBtn: "Close"
    },
    pricing: {
      unsignedNote: "Not code-signed: the first launch needs your approval.",
      unsignedLink: "See how"
    },
    footer: { support: "Support" },
    faqSupport: "Contact support"
  }
}
