import { apiRequest } from './client'

export async function checkoutPreview(shippingAddressId, billingAddressId) {
  const data = await apiRequest('/orders/checkout_preview', {
    method: 'POST',
    body: JSON.stringify({
      checkout: {
        shipping_address_id: shippingAddressId,
        billing_address_id: billingAddressId,
      },
    }),
  })
  return data.preview
}

export async function placeOrder(shippingAddressId, billingAddressId, idempotencyKey) {
  const data = await apiRequest('/orders', {
    method: 'POST',
    body: JSON.stringify({
      checkout: {
        shipping_address_id: shippingAddressId,
        billing_address_id: billingAddressId,
        idempotency_key: idempotencyKey,
      },
    }),
  })
  return data.order
}

export async function listOrders() {
  const data = await apiRequest('/orders')
  return data.orders
}

export async function getOrder(id) {
  const data = await apiRequest(`/orders/${id}`)
  return data.order
}

export async function cancelOrder(id, note) {
  const data = await apiRequest(`/orders/${id}/cancel`, {
    method: 'POST',
    body: JSON.stringify({ note }),
  })
  return data.order
}
