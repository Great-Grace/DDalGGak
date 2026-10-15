// The release zip is only reachable through /api/download after the purchase is verified.
export function onRequest() {
  return new Response('Not found', { status: 404 })
}
