import { apiRequest } from './client'

export function getInventories(page = 1, stockStatus = '') {
  const params = new URLSearchParams({
    page: String(page),
  })

  if (stockStatus) {
    params.set('stock_status', stockStatus)
  }

  return apiRequest(`/inventories?${params.toString()}`)
}

export function getInventory(id) {
  return apiRequest(`/inventories/${id}`)
}

export function adjustStock(id, adjustment) {
  return apiRequest(`/inventories/${id}/adjust`, {
    method: 'POST',
    body: JSON.stringify({ adjustment }),
  })
}

export function updateStockThreshold(id, threshold) {
  return apiRequest(`/inventories/${id}`, {
    method: 'PATCH',
    body: JSON.stringify({
      inventory: {
        low_stock_threshold: threshold,
      },
    }),
  })
}

export function getInventoryMovements(id, page = 1) {
  return apiRequest(
    `/inventories/${id}/movements?page=${page}`,
  )
}