import { useState, useEffect, useCallback } from 'react'
import { TRANSLATIONS } from '../translations'
import { LANG_STORAGE_KEY } from '../constants'

function detectInitialLang() {
  try {
    const saved = window.localStorage.getItem(LANG_STORAGE_KEY)
    if (saved && TRANSLATIONS[saved]) return saved
  } catch {
    // storage unavailable (private mode, blocked): fall through to navigator
  }
  const nav = (typeof navigator !== 'undefined' && navigator.language) || 'ko'
  return nav.toLowerCase().startsWith('ko') ? 'ko' : 'en'
}

export function useLanguage() {
  const [lang, setLang] = useState(detectInitialLang)

  useEffect(() => {
    document.documentElement.lang = lang
    try {
      window.localStorage.setItem(LANG_STORAGE_KEY, lang)
    } catch {
      // ignore persistence failure
    }
  }, [lang])

  const toggleLang = useCallback(() => {
    setLang((prev) => (prev === 'ko' ? 'en' : 'ko'))
  }, [])

  return { lang, t: TRANSLATIONS[lang], toggleLang }
}
