// Phase 2 additions (kept separate so translations.js stays under 300 lines)
export const EXTRA = {
  ko: {
    desk: { soundHint: "소리를 켜고 눌러보세요" },
    specs: {
      highlights: [
        { val: "0.8", unit: "ms", label: "합성 지연시간" },
        { val: "<15", unit: "MB", label: "RAM 사용량" },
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
        { val: "0.8", unit: "ms", label: "Synth latency" },
        { val: "<15", unit: "MB", label: "RAM footprint" },
        { val: "0", unit: "byte", label: "Network traffic" },
        { val: "44.1", unit: "kHz", label: "Audio sampling" }
      ],
      fullTable: "Full specifications"
    }
  }
}
