import { PADDLE_PRODUCT_ID, PADDLE_SANDBOX, PADDLE_VENDOR_ID } from '../constants'

// Paddle Classic Paddle.js (v1). Loaded on first use so visitors who never buy load nothing from Paddle.
const PADDLE_SCRIPT_URL = 'https://cdn.paddle.com/paddle/paddle.js'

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
      Paddle.Setup({
        vendor: PADDLE_VENDOR_ID,
        eventCallback: (data) => listener?.(data),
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
 * onComplete fires once the overlay closes after a completed purchase
 * (Paddle emails the download link; we then show the install guide).
 */
export async function openCheckout({ onComplete } = {}) {
  const Paddle = await loadPaddle()
  let completed = false
  listener = (data) => {
    if (data?.event === 'Checkout.Complete') completed = true
    if (data?.event === 'Checkout.Close') {
      listener = null
      if (completed) onComplete?.()
    }
  }
  Paddle.Checkout.open({ product: PADDLE_PRODUCT_ID })
}
