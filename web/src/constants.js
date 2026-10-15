const env = import.meta.env

// Paddle Classic. Vendor and product IDs are public values (they appear in the page either way).
// Unset in local dev: the buy button renders disabled with a "coming soon" note.
export const PADDLE_VENDOR_ID = Number(env.VITE_PADDLE_VENDOR_ID) || null
export const PADDLE_PRODUCT_ID = Number(env.VITE_PADDLE_PRODUCT_ID) || null
export const PADDLE_SANDBOX = env.VITE_PADDLE_ENV === 'sandbox'
export const CHECKOUT_READY = Boolean(PADDLE_VENDOR_ID && PADDLE_PRODUCT_ID)

// Seller identity required by Paddle in the terms and privacy notice.
export const SELLER_NAME = env.VITE_SELLER_NAME || 'DDalGGak'
// Support contact. Intentionally no default: when unset, support links are not rendered.
export const SUPPORT_EMAIL = env.VITE_SUPPORT_EMAIL || ''
export const POLICY_UPDATED = '2026-10-16'
export const PRICE_USD = '$2.00'

export const LOGO_SRC = '/DDalGGakIcon.svg'
export const LANG_STORAGE_KEY = 'ddalggak-lang'
