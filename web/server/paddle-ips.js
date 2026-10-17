// Webhook source allowlist. Paddle publishes its sending IPs at GET /ips; the list can change,
// so it is fetched (and cached per isolate) instead of hard-coded.

import { paddleApiBase } from './paddle.js'

const CACHE_MS = 10 * 60 * 1000
const cache = new Map()

function ipv4ToInt(ip) {
  const parts = ip.split('.')
  if (parts.length !== 4) return null
  let value = 0
  for (const part of parts) {
    if (!/^\d{1,3}$/.test(part) || Number(part) > 255) return null
    value = value * 256 + Number(part)
  }
  return value
}

export function ipInCidrs(ip, cidrs) {
  const address = ipv4ToInt(ip ?? '')
  if (address === null) return false
  return cidrs.some((cidr) => {
    const [base, bits = '32'] = cidr.split('/')
    const network = ipv4ToInt(base)
    const size = 2 ** (32 - Number(bits))
    return network !== null && Math.floor(address / size) === Math.floor(network / size)
  })
}

/** Paddle's current webhook IPv4 CIDRs for the account the API key belongs to. Throws if unavailable. */
export async function paddleWebhookCidrs(env, fetchImpl = fetch, now = Date.now()) {
  const base = paddleApiBase(env)
  const hit = cache.get(base)
  if (hit && now - hit.at < CACHE_MS) return hit.cidrs

  const response = await fetchImpl(`${base}/ips`)
  if (!response.ok) throw new Error(`Paddle /ips returned ${response.status}`)
  const cidrs = (await response.json())?.data?.ipv4_cidrs
  if (!Array.isArray(cidrs) || cidrs.length === 0) throw new Error('Paddle /ips returned no ipv4_cidrs')
  cache.set(base, { at: now, cidrs })
  return cidrs
}

export function clearPaddleIpCache() {
  cache.clear()
}
