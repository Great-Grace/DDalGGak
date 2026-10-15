// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const PRICE = 'pri_01ktn7ychhbc7ye6zc9vgsc639'

function installFakePaddle() {
  const fake = {
    Environment: { set: vi.fn() },
    Initialize: vi.fn(),
    Checkout: { open: vi.fn() },
  }
  // Simulate the CDN script: appending it defines window.Paddle and fires onload.
  const append = document.head.appendChild.bind(document.head)
  vi.spyOn(document.head, 'appendChild').mockImplementation((node) => {
    append(node)
    if (node.tagName === 'SCRIPT') {
      window.Paddle = fake
      queueMicrotask(() => node.onload())
    }
    return node
  })
  return fake
}

async function loadModule(env) {
  vi.resetModules()
  for (const [k, v] of Object.entries(env)) vi.stubEnv(k, v)
  return import('./paddle.js')
}

describe('openCheckout (Paddle Billing, Paddle.js v2)', () => {
  beforeEach(() => {
    delete window.Paddle
    document.head.innerHTML = ''
  })
  afterEach(() => {
    vi.restoreAllMocks()
    vi.unstubAllEnvs()
  })

  it('loads Paddle.js v2 once, initializes with the token and opens the configured price', async () => {
    const fake = installFakePaddle()
    const { openCheckout } = await loadModule({ VITE_PADDLE_CLIENT_TOKEN: 'live_abc123', VITE_PADDLE_PRICE_ID: PRICE })

    await openCheckout({ locale: 'ko' })
    await openCheckout()

    expect(document.querySelectorAll('script[src="https://cdn.paddle.com/paddle/v2/paddle.js"]')).toHaveLength(1)
    expect(fake.Initialize).toHaveBeenCalledTimes(1)
    expect(fake.Initialize.mock.calls[0][0].token).toBe('live_abc123')
    expect(fake.Environment.set).not.toHaveBeenCalled()
    expect(fake.Checkout.open.mock.calls[0][0]).toEqual({
      items: [{ priceId: PRICE, quantity: 1 }],
      settings: { displayMode: 'overlay', theme: 'dark', locale: 'ko' },
    })
  })

  it('switches to sandbox for a test_ token', async () => {
    const fake = installFakePaddle()
    const { openCheckout } = await loadModule({ VITE_PADDLE_CLIENT_TOKEN: 'test_abc123', VITE_PADDLE_PRICE_ID: PRICE })

    await openCheckout()

    expect(fake.Environment.set).toHaveBeenCalledWith('sandbox')
  })

  it('passes the transaction ID from checkout.completed to onComplete', async () => {
    const fake = installFakePaddle()
    const { openCheckout } = await loadModule({ VITE_PADDLE_CLIENT_TOKEN: 'test_x', VITE_PADDLE_PRICE_ID: PRICE })
    const onComplete = vi.fn()

    await openCheckout({ onComplete })
    const emit = fake.Initialize.mock.calls[0][0].eventCallback
    emit({ name: 'checkout.loaded', data: {} })
    expect(onComplete).not.toHaveBeenCalled()
    emit({ name: 'checkout.completed', data: { transaction_id: 'txn_01k9ppwf885xk7azx0xgnp6kp1', status: 'completed' } })
    expect(onComplete).toHaveBeenCalledWith('txn_01k9ppwf885xk7azx0xgnp6kp1')
  })

  it('rejects and allows a retry when the script fails to load', async () => {
    const append = document.head.appendChild.bind(document.head)
    vi.spyOn(document.head, 'appendChild').mockImplementation((node) => {
      append(node)
      queueMicrotask(() => node.onerror())
      return node
    })
    const { openCheckout } = await loadModule({ VITE_PADDLE_CLIENT_TOKEN: 'test_x', VITE_PADDLE_PRICE_ID: PRICE })

    await expect(openCheckout()).rejects.toThrow('Failed to load Paddle.js')
    await expect(openCheckout()).rejects.toThrow('Failed to load Paddle.js')
    expect(document.head.appendChild).toHaveBeenCalledTimes(2)
  })
})
