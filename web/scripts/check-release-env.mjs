// Fails the production build when values required for a live Paddle checkout are missing.
import { loadEnv } from 'vite'

const env = { ...loadEnv('production', process.cwd(), 'VITE_'), ...process.env }
const errors = []

for (const key of ['VITE_PADDLE_VENDOR_ID', 'VITE_PADDLE_PRODUCT_ID']) {
  if (!/^\d+$/.test(env[key] ?? '')) errors.push(`${key} must be a numeric Paddle Classic ID`)
}
if (!env.VITE_SELLER_NAME?.trim()) errors.push('VITE_SELLER_NAME is required (legal name for Terms/Privacy)')
if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(env.VITE_SUPPORT_EMAIL ?? '')) errors.push('VITE_SUPPORT_EMAIL must be an email address')
if (env.VITE_PADDLE_ENV === 'sandbox' && env.ALLOW_SANDBOX !== '1') {
  errors.push('VITE_PADDLE_ENV=sandbox in a release build (set ALLOW_SANDBOX=1 for a staging deploy)')
}

if (errors.length) {
  console.error('check-release-env: failed\n' + errors.map((e) => `  - ${e}`).join('\n'))
  process.exit(1)
}
console.log('check-release-env: passed')
