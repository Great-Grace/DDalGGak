// Unsigned-app guide + support strings (kept separate so translations.js stays under 300 lines)
export const GUIDE = {
  ko: {
    guide: {
      title: "처음 실행할 때 승인이 필요합니다",
      subtitle: "딸깍은 Apple 개발자 서명·공증을 받지 않은 앱입니다. 그래서 첫 실행 때 macOS가 경고를 띄우며, 아래 순서로 한 번만 승인하면 이후에는 묻지 않습니다.",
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
      closeBtn: "닫기"
    },
    pricing: {
      unsignedNote: "Apple 미서명 앱: 첫 실행 시 승인이 필요합니다.",
      unsignedLink: "안내 보기"
    },
    footer: { support: "지원 문의" },
    faqSupport: "지원 문의하기"
  },
  en: {
    guide: {
      title: "First launch needs your approval",
      subtitle: "DDalGGak is not signed or notarized by Apple, so macOS shows a warning the first time. Approve it once with the steps below and it will not ask again.",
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
      closeBtn: "Close"
    },
    pricing: {
      unsignedNote: "Not Apple-signed: first launch needs your approval.",
      unsignedLink: "See how"
    },
    footer: { support: "Support" },
    faqSupport: "Contact support"
  }
}
