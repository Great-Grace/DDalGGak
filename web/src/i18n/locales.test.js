import { describe, expect, it } from 'vitest'
import { BASE_LEGAL_EN } from '../legal/content'
import { SOURCE_EN, TRANSLATIONS } from '../translations'
import { LANGUAGE_CODES, matchLanguage, paddleLocale } from './languages'

const ADDED = LANGUAGE_CODES.filter((code) => code !== 'ko' && code !== 'en')
const siteLocales = import.meta.glob('./locales/*.js', { eager: true, import: 'default' })
const legalLocales = import.meta.glob('../legal/locales/*.js', { eager: true, import: 'default' })

// Paths where the translation is missing, empty, the wrong type, or an array of a different length.
function gaps(value, english, path = '') {
  if (Array.isArray(english)) {
    if (!Array.isArray(value) || value.length !== english.length) return [path]
    return english.flatMap((item, i) => gaps(value[i], item, `${path}[${i}]`))
  }
  if (english && typeof english === 'object') {
    if (!value || typeof value !== 'object') return [path]
    return Object.keys(english).flatMap((key) => gaps(value[key], english[key], path ? `${path}.${key}` : key))
  }
  return typeof value === typeof english && value !== '' ? [] : [path]
}

const ctx = { seller: 'Hong Gildong', price: '$2.00', updated: '2026-10-18', supportEmail: 'help@example.com' }

describe.each(ADDED)('%s translation', (code) => {
  it('covers every English site string', () => {
    const locale = siteLocales[`./locales/${code}.js`]
    expect(locale, `missing src/i18n/locales/${code}.js`).toBeTruthy()
    expect(gaps(locale.base, SOURCE_EN.base)).toEqual([])
    expect(gaps(locale.extra, SOURCE_EN.extra)).toEqual([])
    expect(gaps(locale.guide, SOURCE_EN.guide)).toEqual([])
  })

  it('covers every English policy section and keeps the seller, Merchant of Record and refund terms', () => {
    const factory = legalLocales[`../legal/locales/${code}.js`]
    expect(typeof factory, `missing src/legal/locales/${code}.js`).toBe('function')
    const legal = factory(ctx)
    expect(gaps(legal, { ...BASE_LEGAL_EN, notice: 'x' })).toEqual([])
    const text = (page) => legal[page].sections.flat().join(' ')
    expect(text('terms')).toContain('Hong Gildong')
    expect(text('privacy')).toContain('Hong Gildong')
    expect(text('terms')).toContain('Paddle')
    expect(text('refund')).toMatch(/14|١٤|१४/)
    expect(text('refund')).toContain('help@example.com')
  })

  it('keeps technical values identical to English', () => {
    const t = TRANSLATIONS[code]
    expect(t.guide.cmd).toBe(TRANSLATIONS.en.guide.cmd)
    expect(t.specs.highlights.map((h) => h.val)).toEqual(TRANSLATIONS.en.specs.highlights.map((h) => h.val))
  })
})

describe('language detection', () => {
  it('matches the first supported browser language and falls back to English', () => {
    expect(matchLanguage(['zh-CN', 'en'])).toBe('zh')
    expect(matchLanguage(['pt-BR', 'ar-AE'])).toBe('ar')
    expect(matchLanguage(['pt-BR'])).toBe('en')
    expect(matchLanguage([])).toBe('en')
    expect(paddleLocale('zh')).toBe('zh-Hans')
    expect(paddleLocale('hi')).toBe('en')
  })
})
