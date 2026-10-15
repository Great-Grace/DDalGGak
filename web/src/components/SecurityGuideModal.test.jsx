// @vitest-environment jsdom
import { describe, expect, it } from 'vitest'
import { renderToStaticMarkup } from 'react-dom/server'
import SecurityGuideModal from './SecurityGuideModal'
import { TRANSLATIONS } from '../translations'

const text = (element) => {
  const div = document.createElement('div')
  div.innerHTML = renderToStaticMarkup(element)
  return div.textContent
}

describe('SecurityGuideModal', () => {
  for (const lang of ['ko', 'en']) {
    const t = TRANSLATIONS[lang]

    it(`[${lang}] shows the purchase banner only after checkout and always lists the permission steps`, () => {
      const before = text(<SecurityGuideModal isOpen onClose={() => {}} t={t} />)
      const after = text(<SecurityGuideModal isOpen onClose={() => {}} t={t} transactionId="txn_01k9ppwf885xk7azx0xgnp6kp1" />)

      expect(before).not.toContain(t.guide.purchasedTitle)
      expect(after).toContain(t.guide.purchasedTitle)
      expect(after).toContain(t.guide.downloadBtn)
      expect(after).toContain('txn_01k9ppwf885xk7azx0xgnp6kp1')
      expect(before).toContain(t.guide.permTitle)
      for (const step of t.guide.perm) expect(before).toContain(step)
    })
  }

  it('renders nothing when closed', () => {
    expect(renderToStaticMarkup(<SecurityGuideModal isOpen={false} onClose={() => {}} t={TRANSLATIONS.ko} />)).toBe('')
  })
})
