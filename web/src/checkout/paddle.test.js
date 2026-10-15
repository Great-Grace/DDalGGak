// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

function installFakePaddle() {
  const fake = {
    Environment: { set: vi.fn() },
    Setup: vi.fn(),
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

describe('openCheckout (Paddle Classic)', () => {
  beforeEach(() => {
    delete window.Paddle
    document.head.innerHTML = ''
  })
  afterEach(() => {
    vi.restoreAllMocks()
    vi.unstubAllEnvs()
  })

  it('loads Paddle.js once, sets up the vendor and opens the configured product', async () => {
    const fake = installFakePaddle()
    const { openCheckout } = await loadModule({ VITE_PADDLE_VENDOR_ID: '1234', VITE_PADDLE_PRODUCT_ID: '5678' })

    await openCheckout()
    await openCheckout()

    expect(document.querySelectorAll('script[src="https://cdn.paddle.com/paddle/paddle.js"]')).toHaveLength(1)
    expect(fake.Setup).toHaveBeenCalledTimes(1)
    expect(fake.Setup.mock.calls[0][0].vendor).toBe(1234)
    expect(fake.Environment.set).not.toHaveBeenCalled()
    expect(fake.Checkout.open).toHaveBeenCalledWith({ product: 5678 })
  })

  it('uses the sandbox environment when configured', async () => {
    const fake = installFakePaddle()
    const { openCheckout } = await loadModule({
      VITE_PADDLE_VENDOR_ID: '1', VITE_PADDLE_PRODUCT_ID: '2', VITE_PADDLE_ENV: 'sandbox',
    })

    await openCheckout()

    expect(fake.Environment.set).toHaveBeenCalledWith('sandbox')
  })

  it('calls onComplete only when the overlay closes after a completed checkout', async () => {
    const fake = installFakePaddle()
    const { openCheckout } = await loadModule({ VITE_PADDLE_VENDOR_ID: '1', VITE_PADDLE_PRODUCT_ID: '2' })
    const onComplete = vi.fn()

    await openCheckout({ onComplete })
    const emit = fake.Setup.mock.calls[0][0].eventCallback
    emit({ event: 'Checkout.Close' })
    expect(onComplete).not.toHaveBeenCalled()

    await openCheckout({ onComplete })
    emit({ event: 'Checkout.Complete' })
    expect(onComplete).not.toHaveBeenCalled()
    emit({ event: 'Checkout.Close' })
    expect(onComplete).toHaveBeenCalledTimes(1)
  })

  it('rejects and allows a retry when the script fails to load', async () => {
    const append = document.head.appendChild.bind(document.head)
    vi.spyOn(document.head, 'appendChild').mockImplementation((node) => {
      append(node)
      queueMicrotask(() => node.onerror())
      return node
    })
    const { openCheckout } = await loadModule({ VITE_PADDLE_VENDOR_ID: '1', VITE_PADDLE_PRODUCT_ID: '2' })

    await expect(openCheckout()).rejects.toThrow('Failed to load Paddle.js')
    await expect(openCheckout()).rejects.toThrow('Failed to load Paddle.js')
    expect(document.head.appendChild).toHaveBeenCalledTimes(2)
  })
})
