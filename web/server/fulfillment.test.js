import { createHmac } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { onRequestPost } from '../functions/api/paddle-webhook.js'
import { purchaseGrantsAccess } from './fulfillment.js'
import { clearPaddleIpCache, ipInCidrs } from './paddle-ips.js'

const SECRET = 'pdl_ntfset_test_secret'
const PRICE = 'pri_01ktn7ychhbc7ye6zc9vgsc639'
const TXN = 'txn_01k9ppwf885xk7azx0xgnp6kp1'
const CTM = 'ctm_01k9ppwf885xk7azx0xgnp6kp1'
const PADDLE_IP = '3.208.120.145'
const SANDBOX_IPS = { data: { ipv4_cidrs: [`${PADDLE_IP}/32`, '44.241.183.62/32'] } }

// Minimal D1 surface (prepare → bind → run/first) over SQLite, running the real migration.
function d1() {
  const sqlite = new DatabaseSync(':memory:')
  sqlite.exec(readFileSync(new URL('../migrations/0001_fulfillment.sql', import.meta.url), 'utf8'))
  const db = {
    prepare: (sql) => ({
      bind: (...args) => ({
        run: async () => sqlite.prepare(sql).run(...args),
        first: async () => sqlite.prepare(sql).get(...args) ?? null,
      }),
    }),
    all: (sql) => sqlite.prepare(sql).all(),
  }
  return db
}

const env = (db) => ({ DB: db, PADDLE_API_KEY: 'pdl_sdbx_apikey_test', PADDLE_NOTIFICATION_WEBHOOK_SECRET: SECRET, PADDLE_PRICE_ID: PRICE })

const sign = (body, secret = SECRET, ts = Math.floor(Date.now() / 1000)) =>
  `ts=${ts};h1=${createHmac('sha256', secret).update(`${ts}:${body}`).digest('hex')}`

function deliver(db, payload, { signature, rawBody, ip = PADDLE_IP } = {}) {
  const body = rawBody ?? JSON.stringify(payload)
  const request = new Request('https://ddalggak.test/api/paddle-webhook', {
    method: 'POST',
    headers: { 'paddle-signature': signature ?? sign(body), 'cf-connecting-ip': ip },
    body,
  })
  return onRequestPost({ request, env: env(db) })
}

const event = (type, data, id = 'evt_01k9ppwf885xk7azx0xgnp6kp1') => ({
  event_id: id,
  event_type: type,
  occurred_at: data.updated_at,
  notification_id: 'ntf_01k9ppwf885xk7azx0xgnp6kp1',
  data,
})

const transaction = (updatedAt, status = 'completed', priceId = PRICE) =>
  event('transaction.completed', {
    id: TXN,
    status,
    customer_id: CTM,
    currency_code: 'USD',
    origin: 'web',
    collection_mode: 'automatic',
    items: [
      {
        quantity: 1,
        price: {
          id: priceId,
          product_id: 'pro_01k9ppwf885xk7azx0xgnp6kp1',
          description: 'DDalGGak',
          tax_mode: 'account_setting',
          unit_price: { amount: '200', currency_code: 'USD' },
          quantity: { minimum: 1, maximum: 1 },
          status: 'active',
        },
      },
    ],
    payments: [],
    created_at: '2026-10-17T10:00:00.000000Z',
    updated_at: updatedAt,
  })

const customer = (email, updatedAt) =>
  event('customer.updated', { id: CTM, email, marketing_consent: false, status: 'active', locale: 'en', created_at: '2026-10-17T10:00:00.000000Z', updated_at: updatedAt })

describe('paddle webhook', () => {
  let ipsFetch
  beforeEach(() => {
    clearPaddleIpCache()
    ipsFetch = vi.fn(async () => Response.json(SANDBOX_IPS))
    vi.stubGlobal('fetch', ipsFetch)
  })
  afterEach(() => vi.unstubAllGlobals())

  it('rejects deliveries from outside Paddle IPs before verifying, and asks the sandbox host for the list', async () => {
    const db = d1()
    const response = await deliver(db, transaction('2026-10-17T10:00:05.000000Z'), { ip: '203.0.113.9' })
    expect(response.status).toBe(403)
    expect(ipsFetch).toHaveBeenCalledWith('https://sandbox-api.paddle.com/ips')
    expect(db.all('SELECT * FROM purchases')).toEqual([])
  })

  it('returns a retryable 500 when the Paddle IP list is unavailable', async () => {
    ipsFetch.mockImplementation(async () => new Response('down', { status: 503 }))
    expect((await deliver(d1(), transaction('2026-10-17T10:00:05.000000Z'))).status).toBe(500)
  })

  it('stores a verified transaction.completed and grants download access', async () => {
    const db = d1()
    const response = await deliver(db, transaction('2026-10-17T10:00:05.000000Z'))
    expect(response.status).toBe(200)
    expect(await purchaseGrantsAccess(db, TXN, PRICE)).toBe(true)
    expect(await purchaseGrantsAccess(db, 'txn_01k9ppwf885xk7azx0xgnp6kp9', PRICE)).toBeNull()
  })

  it('rejects bad signatures, other secrets and stale timestamps with a non-2xx and writes nothing', async () => {
    const db = d1()
    const body = JSON.stringify(transaction('2026-10-17T10:00:05.000000Z'))
    const attempts = [
      { rawBody: body, signature: 'ts=1;h1=deadbeef' },
      { rawBody: body, signature: sign(body, 'pdl_ntfset_other') },
      { rawBody: body, signature: sign(body, SECRET, Math.floor(Date.now() / 1000) - 60) },
      // Re-serialized JSON is a different byte sequence than what was signed.
      { rawBody: JSON.stringify(JSON.parse(body), null, 2), signature: sign(body) },
    ]
    for (const attempt of attempts) {
      const response = await deliver(db, null, attempt)
      expect(response.status).toBeGreaterThanOrEqual(400)
    }
    expect(db.all('SELECT * FROM purchases')).toEqual([])
  })

  it('is idempotent and ignores an older delivery that arrives late', async () => {
    const db = d1()
    await deliver(db, customer('new@example.com', '2026-10-17T10:00:09.000000Z'))
    await deliver(db, customer('new@example.com', '2026-10-17T10:00:09.000000Z'))
    await deliver(db, customer('old@example.com', '2026-10-17T10:00:01.000000Z'))
    expect(db.all('SELECT customer_id, email FROM customers')).toEqual([{ customer_id: CTM, email: 'new@example.com' }])
  })

  it('records a purchase that arrives before its customer', async () => {
    const db = d1()
    expect((await deliver(db, transaction('2026-10-17T10:00:05.000000Z'))).status).toBe(200)
    expect(db.all('SELECT customer_id FROM purchases')).toEqual([{ customer_id: CTM }])
  })

  it('does not grant access for another product', async () => {
    const db = d1()
    await deliver(db, transaction('2026-10-17T10:00:05.000000Z', 'completed', 'pri_01k9ppwf885xk7azx0xgnp6kp9'))
    expect(await purchaseGrantsAccess(db, TXN, PRICE)).toBe(false)
  })

  it('acknowledges event types it does not handle', async () => {
    const db = d1()
    const response = await deliver(db, event('product.updated', { id: 'pro_x', updated_at: '2026-10-17T10:00:00.000000Z' }))
    expect(response.status).toBe(200)
  })
})

describe('ipInCidrs', () => {
  it('matches exact /32 hosts and wider ranges, and rejects malformed input', () => {
    expect(ipInCidrs('34.237.3.244', ['34.237.3.244/32'])).toBe(true)
    expect(ipInCidrs('34.237.3.245', ['34.237.3.244/32'])).toBe(false)
    expect(ipInCidrs('10.1.2.3', ['10.0.0.0/8'])).toBe(true)
    for (const bad of [null, '', '::1', '1.2.3', '1.2.3.256', '1.2.3.4.5']) expect(ipInCidrs(bad, ['1.2.3.4/32'])).toBe(false)
  })
})
