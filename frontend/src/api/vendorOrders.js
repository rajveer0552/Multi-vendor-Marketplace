import { apiRequest } from './client'

export async function listVendorOrders() {
  const data = await apiRequest('/vendor_orders')
  return data.vendor_orders
}

export async function getVendorOrder(id) {
  const data = await apiRequest(`/vendor_orders/${id}`)
  return data.vendor_order
}

export async function advanceVendorOrder(id, toStatus, trackingNumber, carrier) {
  const data = await apiRequest(`/vendor_orders/${id}/advance`, {
    method: 'PATCH',
    body: JSON.stringify({
      to_status: toStatus,
      tracking_number: trackingNumber,
      carrier,
    }),
  })
  return data.vendor_order
}
