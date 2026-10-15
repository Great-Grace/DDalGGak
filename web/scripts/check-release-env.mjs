// Fails the production build when values required for a live Paddle checkout are missing.
import { loadEnv } from 'vite'

const env = { ...loadEnv('production', process.cwd(), 'VITE_'), ...process.env }
const errors = []

if (!/^(live|test)_[A-Za-z0-9]+$/.test(env.VITE_PADDLE_CLIENT_TOKEN ?? '')) {
  errors.push('VITE_PADDLE_CLIENT_TOKEN must be a Paddle client-side token (live_… or test_…)')
}
if (!/^pri_[a-z0-9]{26}$/.test(env.VITE_PADDLE_PRICE_ID ?? '')) errors.push('VITE_PADDLE_PRICE_ID must be a Paddle price ID (pri_…)')
if (!env.VITE_SELLER_NAME?.trim()) errors.push('VITE_SELLER_NAME is required (legal name for Terms/Privacy)')
if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(env.VITE_SUPPORT_EMAIL ?? '')) errors.push('VITE_SUPPORT_EMAIL must be an email address')
if (env.VITE_PADDLE_CLIENT_TOKEN?.startsWith('test_') && env.ALLOW_SANDBOX !== '1') {
  errors.push('sandbox client token in a release build (set ALLOW_SANDBOX=1 for a staging deploy)')
}

if (errors.length) {
  console.error('check-release-env: failed\n' + errors.map((e) => `  - ${e}`).join('\n'))
  process.exit(1)
}
console.log('check-release-env: passed')
