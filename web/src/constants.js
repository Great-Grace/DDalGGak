const env = import.meta.env

// Paddle Billing. The client-side token (test_… / live_…) and price ID are public values.
// Unset in local dev: the buy button renders disabled with a "coming soon" note.
export const PADDLE_CLIENT_TOKEN = env.VITE_PADDLE_CLIENT_TOKEN || ''
export const PADDLE_PRICE_ID = env.VITE_PADDLE_PRICE_ID || ''
export const PADDLE_SANDBOX = PADDLE_CLIENT_TOKEN.startsWith('test_')
export const CHECKOUT_READY = Boolean(PADDLE_CLIENT_TOKEN && PADDLE_PRICE_ID)

// Seller identity required by Paddle in the terms and privacy notice.
export const SELLER_NAME = env.VITE_SELLER_NAME || 'DDalGGak'
// Support contact. Intentionally no default: when unset, support links are not rendered.
export const SUPPORT_EMAIL = env.VITE_SUPPORT_EMAIL || ''
export const POLICY_UPDATED = '2026-10-16'
export const PRICE_USD = '$2.00'

export const LOGO_SRC = '/DDalGGakIcon.svg'
export const LANG_STORAGE_KEY = 'ddalggak-lang'
export const PURCHASE_STORAGE_KEY = 'ddalggak-transaction'

/** Download endpoint (Cloudflare Pages Function) that verifies the Paddle transaction first. One purchase covers both OSes. */
export const downloadUrl = (transactionId, os = 'mac') =>
  `/api/download?txn=${encodeURIComponent(transactionId)}${os === 'windows' ? '&os=windows' : ''}`
