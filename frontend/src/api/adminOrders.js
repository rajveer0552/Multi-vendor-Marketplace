import { apiRequest } from './client'

export async function listAdminOrders(filters = {}) {
  const params = new URLSearchParams()
  if (filters.order_status) params.set('order_status', filters.order_status)
  if (filters.payment_status) params.set('payment_status', filters.payment_status)
  if (filters.customer_id) params.set('customer_id', filters.customer_id)
  if (filters.vendor_profile_id) params.set('vendor_profile_id', filters.vendor_profile_id)

  const query = params.toString() ? `?${params.toString()}` : ''
  const data = await apiRequest(`/admin/orders${query}`)
  return data.orders
}

export async function getAdminOrder(id) {
  const data = await apiRequest(`/admin/orders/${id}`)
  return data.order
}

export async function forceTransitionOrder(id, toStatus, note) {
  const data = await apiRequest(`/admin/orders/${id}/transition`, {
    method: 'PATCH',
    body: JSON.stringify({ to_status: toStatus, note }),
  })
  return data.order
}

export async function updatePaymentStatus(id, paymentStatus) {
  const data = await apiRequest(`/admin/orders/${id}/update_payment_status`, {
    method: 'PATCH',
    body: JSON.stringify({ payment_status: paymentStatus }),
  })
  return data.order
}
