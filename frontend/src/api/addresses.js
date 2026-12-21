import { apiRequest } from './client'

export async function listAddresses() {
  const data = await apiRequest('/addresses')
  return data.addresses
}

export async function getAddress(id) {
  const data = await apiRequest(`/addresses/${id}`)
  return data.address
}

export async function createAddress(params) {
  const data = await apiRequest('/addresses', {
    method: 'POST',
    body: JSON.stringify({ address: params }),
  })
  return data.address
}

export async function updateAddress(id, params) {
  const data = await apiRequest(`/addresses/${id}`, {
    method: 'PATCH',
    body: JSON.stringify({ address: params }),
  })
  return data.address
}

export async function deleteAddress(id) {
  await apiRequest(`/addresses/${id}`, { method: 'DELETE' })
}

export async function setDefaultShipping(id) {
  const data = await apiRequest(`/addresses/${id}/set_default_shipping`, {
    method: 'PATCH',
  })
  return data.address
}

export async function setDefaultBilling(id) {
  const data = await apiRequest(`/addresses/${id}/set_default_billing`, {
    method: 'PATCH',
  })
  return data.address
}
