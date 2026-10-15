import { PADDLE_CLIENT_TOKEN, PADDLE_PRICE_ID, PADDLE_SANDBOX } from '../constants'

// Paddle Billing Paddle.js (v2). Loaded on first use so visitors who never buy load nothing from Paddle.
const PADDLE_SCRIPT_URL = 'https://cdn.paddle.com/paddle/v2/paddle.js'

let loadPromise = null
let listener = null

function loadPaddle() {
  if (window.Paddle) return Promise.resolve(window.Paddle)
  if (loadPromise) return loadPromise

  loadPromise = new Promise((resolve, reject) => {
    const script = document.createElement('script')
    script.src = PADDLE_SCRIPT_URL
    script.async = true
    script.onload = () => {
      const Paddle = window.Paddle
      if (!Paddle) {
        reject(new Error('Paddle.js loaded without window.Paddle'))
        return
      }
      if (PADDLE_SANDBOX) Paddle.Environment.set('sandbox')
      Paddle.Initialize({
        token: PADDLE_CLIENT_TOKEN,
        eventCallback: (event) => listener?.(event),
      })
      resolve(Paddle)
    }
    script.onerror = () => {
      loadPromise = null
      script.remove()
      reject(new Error('Failed to load Paddle.js'))
    }
    document.head.appendChild(script)
  })
  return loadPromise
}

/**
 * Opens the Paddle overlay checkout.
 * onComplete(transactionId) fires on checkout.completed; the transaction ID unlocks /api/download.
 */
export async function openCheckout({ onComplete, locale } = {}) {
  const Paddle = await loadPaddle()
  listener = (event) => {
    if (event?.name === 'checkout.completed') {
      const transactionId = event.data?.transaction_id
      if (transactionId) onComplete?.(transactionId)
    }
    if (event?.name === 'checkout.closed') listener = null
  }
  Paddle.Checkout.open({
    items: [{ priceId: PADDLE_PRICE_ID, quantity: 1 }],
    settings: { displayMode: 'overlay', theme: 'dark', ...(locale ? { locale } : {}) },
  })
}
