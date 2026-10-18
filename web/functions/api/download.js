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

// Mac zips ship with the static deploy (small); Windows zips are self-contained .NET builds over the
// 25 MiB Pages asset limit, so they live in the private R2 bucket bound as RELEASES.
const TARGETS = {
  mac: { variable: 'DOWNLOAD_FILE', pattern: /^DDalGGak-[\w.+-]+-macos-arm64\.zip$/ },
  windows: { variable: 'WINDOWS_DOWNLOAD_FILE', pattern: /^DDalGGak-[\w.+-]+-windows-x64\.zip$/ },
}

async function openRelease(target, file, request, env) {
  if (target === TARGETS.windows) {
    const object = await env.RELEASES?.get(file)
    return object ? { body: object.body, size: object.size } : null
  }
  // Served via the ASSETS binding so the static zip URL is never handed out (it 404s directly).
  const asset = await env.ASSETS.fetch(new URL(`/releases/${file}`, request.url))
  return asset.ok ? { body: asset.body, size: asset.headers.get('Content-Length') } : null
}

// GET /api/download?txn=txn_…[&os=windows] → streams the app zip only for a paid DDalGGak transaction.
// One purchase covers both platforms; os defaults to mac for links issued before Windows existed.
export async function onRequestGet({ request, env }) {
  const params = new URL(request.url).searchParams
  const os = params.get('os') ?? 'mac'
  const target = Object.hasOwn(TARGETS, os) ? TARGETS[os] : null
  if (!target) {
    return new Response('Unknown platform.', { status: 400, headers: { 'Content-Type': 'text/plain; charset=utf-8' } })
  }

  const result = await checkAccess(params.get('txn'), env)
  if (!result.ok) {
    return new Response(MESSAGES[result.reason] ?? 'Download failed.', {
      status: result.status,
      headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'no-store' },
    })
  }

  const file = env[target.variable]
  const release = file && target.pattern.test(file) ? await openRelease(target, file, request, env) : null
  if (!release) {
    return new Response(MESSAGES['not-configured'], { status: 503 })
  }
  return new Response(release.body, {
    headers: {
      'Content-Type': 'application/zip',
      'Content-Disposition': `attachment; filename="${file}"`,
      'Cache-Control': 'private, no-store',
      ...(release.size ? { 'Content-Length': String(release.size) } : {}),
    },
  })
}
