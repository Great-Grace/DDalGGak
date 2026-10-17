// Turns verified Paddle webhook events into D1 rows, and answers "may this order download?".
// Deliveries are at-least-once and unordered, so every write is an upsert keyed on the Paddle ID
// that only applies when the incoming entity is at least as new as the stored row.

import { EventName } from '@paddle/paddle-node-sdk'

// Paid means captured but still processing; completed is final. Both are real purchases.
export const PURCHASED_STATUSES = new Set(['paid', 'completed'])

const UPSERT_CUSTOMER = `
INSERT INTO customers (customer_id, email, paddle_updated_at) VALUES (?1, ?2, ?3)
ON CONFLICT (customer_id) DO UPDATE SET
  email = excluded.email,
  paddle_updated_at = excluded.paddle_updated_at,
  updated_at = CURRENT_TIMESTAMP
WHERE excluded.paddle_updated_at >= customers.paddle_updated_at`

const UPSERT_PURCHASE = `
INSERT INTO purchases (transaction_id, customer_id, status, price_id, product_id, paddle_updated_at)
VALUES (?1, ?2, ?3, ?4, ?5, ?6)
ON CONFLICT (transaction_id) DO UPDATE SET
  customer_id = excluded.customer_id,
  status = excluded.status,
  price_id = excluded.price_id,
  product_id = excluded.product_id,
  paddle_updated_at = excluded.paddle_updated_at,
  updated_at = CURRENT_TIMESTAMP
WHERE excluded.paddle_updated_at >= purchases.paddle_updated_at`

/** Routes a verified event to its handler. Other event types are acknowledged and ignored. */
export async function processEvent(event, db, env) {
  switch (event.eventType) {
    case EventName.TransactionCompleted:
      return recordPurchase(event.data, db, env)
    case EventName.CustomerCreated:
    case EventName.CustomerUpdated:
      return recordCustomer(event.data, db)
    default:
      return
  }
}

async function recordCustomer(customer, db) {
  await db.prepare(UPSERT_CUSTOMER).bind(customer.id, customer.email, customer.updatedAt).run()
}

async function recordPurchase(transaction, db, env) {
  // A transaction can carry several items; prefer the DDalGGak line so access checks see our price.
  const items = transaction.items.filter((item) => item.price)
  const item = items.find((i) => i.price.id === env.PADDLE_PRICE_ID) ?? items[0]
  if (!item) return
  await db
    .prepare(UPSERT_PURCHASE)
    .bind(transaction.id, transaction.customerId, transaction.status, item.price.id, item.price.productId, transaction.updatedAt)
    .run()
}

/** True when the mirrored purchase is paid for the DDalGGak price. Null when no row exists yet. */
export async function purchaseGrantsAccess(db, transactionId, priceId) {
  const row = await db.prepare('SELECT status, price_id FROM purchases WHERE transaction_id = ?1').bind(transactionId).first()
  if (!row) return null
  return PURCHASED_STATUSES.has(row.status) && row.price_id === priceId
}
