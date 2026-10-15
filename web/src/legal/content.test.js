import { describe, expect, it, vi } from 'vitest'

describe('policy content required by Paddle domain review', () => {
  it('names the seller, Paddle as Merchant of Record, and a 14-day refund in both languages', async () => {
    vi.resetModules()
    vi.stubEnv('VITE_SELLER_NAME', 'Hong Gildong')
    vi.stubEnv('VITE_SUPPORT_EMAIL', 'help@example.com')
    const { LEGAL } = await import('./content.js')

    for (const lang of ['ko', 'en']) {
      const text = (page) => LEGAL[lang][page].sections.flat().join(' ')
      expect(text('terms')).toContain('Hong Gildong')
      expect(text('privacy')).toContain('Hong Gildong')
      expect(text('terms')).toMatch(/Merchant of Record/)
      expect(text('refund')).toMatch(/14/)
      expect(text('refund')).toContain('help@example.com')
      expect(text('refund')).not.toMatch(/final|환불 불가/i)
    }
    vi.unstubAllEnvs()
  })
})
