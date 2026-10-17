import { Environment, LogLevel, Paddle } from '@paddle/paddle-node-sdk'
import { processEvent } from '../../server/fulfillment.js'
import { ipInCidrs, paddleWebhookCidrs } from '../../server/paddle-ips.js'

// POST /api/paddle-webhook ← Paddle notification destination.
// Only a 2xx stops Paddle's retries, so anything short of a verified, stored event returns 500.
export async function onRequestPost({ request, env }) {
  const signature = request.headers.get('paddle-signature') ?? ''
  // Raw text: the signature covers the exact bytes Paddle sent, so the body must not be parsed first.
  const rawBody = await request.text()
  if (!signature || !rawBody) {
    return Response.json({ error: 'Missing signature or body' }, { status: 400 })
  }
  if (!env.PADDLE_API_KEY || !env.PADDLE_NOTIFICATION_WEBHOOK_SECRET || !env.DB) {
    console.error('paddle-webhook: PADDLE_API_KEY, PADDLE_NOTIFICATION_WEBHOOK_SECRET or DB binding missing')
    return Response.json({ error: 'Not configured' }, { status: 500 })
  }

  try {
    // Cloudflare sets CF-Connecting-IP to the real client address; a forged value cannot pass through.
    const cidrs = await paddleWebhookCidrs(env)
    if (!ipInCidrs(request.headers.get('cf-connecting-ip'), cidrs)) {
      return Response.json({ error: 'Forbidden' }, { status: 403 })
    }
    const paddle = new Paddle(env.PADDLE_API_KEY, {
      environment: env.PADDLE_API_KEY.startsWith('pdl_sdbx_') ? Environment.sandbox : Environment.production,
      logLevel: LogLevel.error,
    })
    const event = await paddle.webhooks.unmarshal(rawBody, env.PADDLE_NOTIFICATION_WEBHOOK_SECRET, signature)
    await processEvent(event, env.DB, env)
    return Response.json({ received: true })
  } catch (error) {
    console.error('paddle-webhook:', error)
    return Response.json({ error: 'Webhook failed' }, { status: 500 })
  }
}
