import { useState, useEffect } from 'react'
import { TRANSLATIONS } from '../translations'
import { LANG_STORAGE_KEY } from '../constants'
import { isSupportedLang, langDir, matchLanguage } from '../i18n/languages'

function detectInitialLang() {
  try {
    const saved = window.localStorage.getItem(LANG_STORAGE_KEY)
    if (isSupportedLang(saved)) return saved
  } catch {
    // storage unavailable (private mode, blocked): fall through to navigator
  }
  if (typeof navigator === 'undefined') return matchLanguage([])
  return matchLanguage(navigator.languages?.length ? navigator.languages : [navigator.language])
}

export function useLanguage() {
  const [lang, setLang] = useState(detectInitialLang)

  useEffect(() => {
    document.documentElement.lang = lang
    document.documentElement.dir = langDir(lang)
    try {
      window.localStorage.setItem(LANG_STORAGE_KEY, lang)
    } catch {
      // ignore persistence failure
    }
  }, [lang])

  const changeLang = (code) => {
    if (isSupportedLang(code)) setLang(code)
  }

  return { lang, t: TRANSLATIONS[lang], changeLang }
}
