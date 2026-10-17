import { describe, expect, it, vi } from 'vitest'
import { verifyPurchase } from './paddle.js'

const TXN = 'txn_01k9ppwf885xk7azx0xgnp6kp1'
const PRICE = 'pri_01ktn7ychhbc7ye6zc9vgsc639'
const env = { PADDLE_API_KEY: 'pdl_sdbx_apikey_test', PADDLE_PRICE_ID: PRICE }

const paddleReturns = (status, body) =>
  vi.fn(async () => new Response(JSON.stringify(body), { status }))

const transaction = (status, priceId = PRICE) => ({ data: { id: TXN, status, items: [{ quantity: 1, price: { id: priceId } }] } })

describe('verifyPurchase', () => {
  it('accepts a paid or completed transaction for our price and queries the sandbox API with the key', async () => {
    for (const status of ['paid', 'completed']) {
      const fetchImpl = paddleReturns(200, transaction(status))
      expect(await verifyPurchase(TXN, env, fetchImpl)).toEqual({ ok: true })
      const [url, init] = fetchImpl.mock.calls[0]
      expect(url).toBe(`https://sandbox-api.paddle.com/transactions/${TXN}`)
      expect(init.headers.Authorization).toBe('Bearer pdl_sdbx_apikey_test')
    }
  })

  it('uses the live API for a live key', async () => {
    const fetchImpl = paddleReturns(200, transaction('completed'))
    await verifyPurchase(TXN, { ...env, PADDLE_API_KEY: 'pdl_live_apikey_x' }, fetchImpl)
    expect(fetchImpl.mock.calls[0][0]).toBe(`https://api.paddle.com/transactions/${TXN}`)
  })

  it('rejects malformed IDs without calling Paddle', async () => {
    const fetchImpl = vi.fn()
    for (const bad of [null, '', 'txn_short', `${TXN}/../x`, 'pri_01ktn7ychhbc7ye6zc9vgsc639']) {
      expect(await verifyPurchase(bad, env, fetchImpl)).toMatchObject({ ok: false, status: 400 })
    }
    expect(fetchImpl).not.toHaveBeenCalled()
  })

  it('rejects unpaid, unknown, other-product and unconfigured cases', async () => {
    expect(await verifyPurchase(TXN, env, paddleReturns(200, transaction('ready')))).toMatchObject({ ok: false, status: 402 })
    expect(await verifyPurchase(TXN, env, paddleReturns(200, transaction('completed', 'pri_other')))).toMatchObject({ ok: false, status: 403 })
    expect(await verifyPurchase(TXN, env, paddleReturns(404, {}))).toMatchObject({ ok: false, status: 404 })
    expect(await verifyPurchase(TXN, env, paddleReturns(500, {}))).toMatchObject({ ok: false, status: 502 })
    expect(await verifyPurchase(TXN, env, vi.fn(async () => { throw new TypeError('network') }))).toMatchObject({ ok: false, status: 502 })
    expect(await verifyPurchase(TXN, {}, vi.fn())).toMatchObject({ ok: false, status: 503 })
  })
})
