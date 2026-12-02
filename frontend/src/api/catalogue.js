import { apiRequest } from './client'

export function getCatalogueProducts(filters = {}) {
  const params = new URLSearchParams()

  Object.entries(filters).forEach(([key, value]) => {
    if (value !== '' && value !== null && value !== undefined) {
      params.set(key, String(value))
    }
  })

  const query = params.toString()

  return apiRequest(
    `/catalogue/products${query ? `?${query}` : ''}`,
  )
}

export function getCatalogueProduct(id) {
  return apiRequest(`/catalogue/products/${id}`)
}

export function getCatalogueCategories() {
  return apiRequest('/catalogue/categories')
}

export function getCatalogueVendors() {
  return apiRequest('/catalogue/vendors')
}