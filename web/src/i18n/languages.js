// Site languages. `paddle` is the locale passed to Paddle Checkout; `dir` drives the page direction.
export const LANGUAGES = [
  { code: 'ko', label: '한국어', paddle: 'ko' },
  { code: 'en', label: 'English', paddle: 'en' },
  { code: 'ja', label: '日本語', paddle: 'ja' },
  { code: 'zh', label: '简体中文', paddle: 'zh-Hans' },
  { code: 'es', label: 'Español', paddle: 'es' },
  { code: 'de', label: 'Deutsch', paddle: 'de' },
  { code: 'fr', label: 'Français', paddle: 'fr' },
  { code: 'hi', label: 'हिन्दी', paddle: 'en' }, // Paddle Checkout ignored 'hi' and used the browser language (checked 2026-10-18)
  { code: 'ar', label: 'العربية', paddle: 'ar', dir: 'rtl' }, // prices are wrapped in U+2066…U+2069 so "$2" is not reordered
]

export const LANGUAGE_CODES = LANGUAGES.map((l) => l.code)
export const FALLBACK_LANG = 'en'

const byCode = new Map(LANGUAGES.map((l) => [l.code, l]))

export const isSupportedLang = (code) => byCode.has(code)
export const langDir = (code) => byCode.get(code)?.dir ?? 'ltr'
export const paddleLocale = (code) => byCode.get(code)?.paddle ?? FALLBACK_LANG

/** First supported language among the browser's preferences (e.g. "zh-CN" → zh, "pt-BR" → skipped). */
export function matchLanguage(preferences) {
  for (const pref of preferences ?? []) {
    const base = String(pref).toLowerCase().split('-')[0]
    if (byCode.has(base)) return base
  }
  return FALLBACK_LANG
}
