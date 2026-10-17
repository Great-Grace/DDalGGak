// Server-side purchase check against the Paddle Billing API.
// Secrets come from Cloudflare Pages environment variables, never from the client bundle.

const API_BASE = {
  sandbox: 'https://sandbox-api.paddle.com',
  live: 'https://api.paddle.com',
}

// Paid means captured but still processing; completed is final. Both are real purchases.
const PURCHASED_STATUSES = new Set(['paid', 'completed'])

export const TRANSACTION_ID_PATTERN = /^txn_[a-z0-9]{26}$/

/** Sandbox or live API host, chosen by the API key so the two accounts can never be crossed. */
export function paddleApiBase(env) {
  // PADDLE_API_BASE is only for local end-to-end tests against a stub server.
  return env.PADDLE_API_BASE || (env.PADDLE_API_KEY?.startsWith('pdl_sdbx_') ? API_BASE.sandbox : API_BASE.live)
}

/**
 * @returns {Promise<{ ok: true } | { ok: false, status: number, reason: string }>}
 */
export async function verifyPurchase(transactionId, env, fetchImpl = fetch) {
  if (!TRANSACTION_ID_PATTERN.test(transactionId ?? '')) {
    return { ok: false, status: 400, reason: 'invalid-transaction' }
  }
  if (!env.PADDLE_API_KEY || !env.PADDLE_PRICE_ID) {
    return { ok: false, status: 503, reason: 'not-configured' }
  }

  const base = paddleApiBase(env)
  let response
  try {
    response = await fetchImpl(`${base}/transactions/${transactionId}`, {
      headers: { Authorization: `Bearer ${env.PADDLE_API_KEY}` },
    })
  } catch {
    return { ok: false, status: 502, reason: 'paddle-unavailable' }
  }
  if (response.status === 404) {
    return { ok: false, status: 404, reason: 'unknown-transaction' }
  }
  if (!response.ok) {
    return { ok: false, status: 502, reason: 'paddle-unavailable' }
  }

  const { data } = await response.json()
  if (!PURCHASED_STATUSES.has(data?.status)) {
    return { ok: false, status: 402, reason: 'not-paid' }
  }
  const boughtThisProduct = (data.items ?? []).some((item) => item?.price?.id === env.PADDLE_PRICE_ID)
  if (!boughtThisProduct) {
    return { ok: false, status: 403, reason: 'different-product' }
  }
  return { ok: true }
}
