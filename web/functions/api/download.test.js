import { describe, expect, it, vi } from 'vitest'
import { onRequestGet } from './download.js'

const TXN = 'txn_01k9ppwf885xk7azx0xgnp6kp1'
const PRICE = 'pri_01ktn7ychhbc7ye6zc9vgsc639'
const MAC = 'DDalGGak-1.1.0-macos-arm64.zip'
const WIN = 'DDalGGak-1.1.0-windows-x64.zip'

// D1 row for a paid purchase, so access is granted without calling Paddle.
const paidDb = (status = 'completed') => ({
  prepare: () => ({ bind: () => ({ first: async () => (status ? { status, price_id: PRICE } : null) }) }),
})

const env = (overrides = {}) => ({
  DB: paidDb(),
  PADDLE_PRICE_ID: PRICE,
  PADDLE_API_KEY: 'pdl_sdbx_apikey_test',
  DOWNLOAD_FILE: MAC,
  WINDOWS_DOWNLOAD_FILE: WIN,
  ASSETS: { fetch: vi.fn(async () => new Response('mac-zip', { headers: { 'Content-Length': '7' } })) },
  RELEASES: { get: vi.fn(async (key) => (key === WIN ? { body: new Response('win-zip').body, size: 7 } : null)) },
  ...overrides,
})

const get = (query, e) => onRequestGet({ request: new Request(`https://ddalggak.test/api/download?${query}`), env: e })

describe('/api/download', () => {
  it('serves the mac zip from static assets by default, for links issued before Windows', async () => {
    const e = env()
    const response = await get(`txn=${TXN}`, e)
    expect(response.status).toBe(200)
    expect(response.headers.get('Content-Disposition')).toContain(MAC)
    expect(await response.text()).toBe('mac-zip')
    expect(e.ASSETS.fetch.mock.calls[0][0].pathname).toBe(`/releases/${MAC}`)
    expect(e.RELEASES.get).not.toHaveBeenCalled()
  })

  it('serves the windows zip from the private R2 bucket for the same purchase', async () => {
    const e = env()
    const response = await get(`txn=${TXN}&os=windows`, e)
    expect(response.status).toBe(200)
    expect(response.headers.get('Content-Disposition')).toContain(WIN)
    expect(response.headers.get('Content-Length')).toBe('7')
    expect(await response.text()).toBe('win-zip')
    expect(e.RELEASES.get).toHaveBeenCalledWith(WIN)
  })

  it('rejects unknown platforms, including inherited object keys, before checking the purchase', async () => {
    for (const os of ['linux', 'toString', '__proto__']) {
      const e = env({ DB: { prepare: vi.fn() } })
      expect((await get(`txn=${TXN}&os=${os}`, e)).status).toBe(400)
      expect(e.DB.prepare).not.toHaveBeenCalled()
    }
  })

  it('returns 503 when the windows build is not configured or missing from R2', async () => {
    expect((await get(`txn=${TXN}&os=windows`, env({ WINDOWS_DOWNLOAD_FILE: undefined }))).status).toBe(503)
    expect((await get(`txn=${TXN}&os=windows`, env({ WINDOWS_DOWNLOAD_FILE: '../secret.zip' }))).status).toBe(503)
    expect((await get(`txn=${TXN}&os=windows`, env({ RELEASES: undefined }))).status).toBe(503)
    expect((await get(`txn=${TXN}&os=windows`, env({ WINDOWS_DOWNLOAD_FILE: 'DDalGGak-9.9.9-windows-x64.zip' }))).status).toBe(503)
  })

  it('does not serve either platform without a valid purchase', async () => {
    expect((await get('txn=bad&os=windows', env())).status).toBe(400)
    // No D1 row and Paddle says the transaction is unknown.
    const fetchMock = vi.spyOn(globalThis, 'fetch').mockResolvedValue(new Response('{}', { status: 404 }))
    const e = env({ DB: paidDb(null) })
    expect((await get(`txn=${TXN}&os=windows`, e)).status).toBe(404)
    expect(e.RELEASES.get).not.toHaveBeenCalled()
    fetchMock.mockRestore()
  })
})
