// Phase 2 additions (kept separate so translations.js stays under 300 lines)
export const EXTRA = {
  ko: {
    desk: { soundHint: "소리를 켜고 눌러보세요" },
    specs: {
      highlights: [
        { val: "<0.8", unit: "ms", label: "재생 예약 지연" },
        { val: "<50", unit: "MB", label: "메모리 사용량" },
        { val: "0", unit: "byte", label: "네트워크 전송" },
        { val: "44.1", unit: "kHz", label: "오디오 샘플링" }
      ],
      fullTable: "전체 사양"
    }
  },
  en: {
    desk: { soundHint: "Turn your sound on and press a key" },
    specs: {
      highlights: [
        { val: "<0.8", unit: "ms", label: "Scheduling latency" },
        { val: "<50", unit: "MB", label: "Memory footprint" },
        { val: "0", unit: "byte", label: "Network traffic" },
        { val: "44.1", unit: "kHz", label: "Audio sampling" }
      ],
      fullTable: "Full specifications"
    }
  }
}
