import { purchaseGrantsAccess } from '../../server/fulfillment.js'
import { TRANSACTION_ID_PATTERN, verifyPurchase } from '../../server/paddle.js'

// The webhook-mirrored row answers first; the Paddle API covers the seconds before
// transaction.completed arrives (the checkout success screen links here immediately).
async function checkAccess(transactionId, env) {
  if (env.DB && env.PADDLE_PRICE_ID && TRANSACTION_ID_PATTERN.test(transactionId ?? '')) {
    if (await purchaseGrantsAccess(env.DB, transactionId, env.PADDLE_PRICE_ID)) return { ok: true }
  }
  return verifyPurchase(transactionId, env)
}

const MESSAGES = {
  'invalid-transaction': 'This download link is not valid.',
  'unknown-transaction': 'We could not find this purchase.',
  'not-paid': 'This purchase has not been paid yet. Try again in a minute.',
  'different-product': 'This purchase is not for DDalGGak.',
  'not-configured': 'Downloads are temporarily unavailable.',
  'paddle-unavailable': 'Payment provider is unreachable. Try again in a minute.',
}

// GET /api/download?txn=txn_… → streams the app zip only for a paid DDalGGak transaction.
export async function onRequestGet({ request, env }) {
  const transactionId = new URL(request.url).searchParams.get('txn')
  const result = await checkAccess(transactionId, env)
  if (!result.ok) {
    return new Response(MESSAGES[result.reason] ?? 'Download failed.', {
      status: result.status,
      headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'no-store' },
    })
  }

  const file = env.DOWNLOAD_FILE
  if (!file || !/^DDalGGak-[\w.+-]+-macos-arm64\.zip$/.test(file)) {
    return new Response(MESSAGES['not-configured'], { status: 503 })
  }
  // Served from the static deploy via the ASSETS binding, so the zip URL is never handed out.
  const asset = await env.ASSETS.fetch(new URL(`/releases/${file}`, request.url))
  if (!asset.ok) {
    return new Response(MESSAGES['not-configured'], { status: 503 })
  }
  return new Response(asset.body, {
    headers: {
      'Content-Type': 'application/zip',
      'Content-Disposition': `attachment; filename="${file}"`,
      'Cache-Control': 'private, no-store',
    },
  })
}
