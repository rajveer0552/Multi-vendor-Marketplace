import { apiRequest } from './client'

export async function getStripeConfig() {
  const data = await apiRequest('/payments/config')
  return data
}

export async function createPaymentIntent(orderId, idempotencyKey) {
  const data = await apiRequest(`/orders/${orderId}/payment`, {
    method: 'POST',
    body: JSON.stringify({ idempotency_key: idempotencyKey }),
  })
  return data
}

export async function getPayment(orderId) {
  const data = await apiRequest(`/orders/${orderId}/payment`)
  return data.payment
}
