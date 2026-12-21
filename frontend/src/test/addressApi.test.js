import { describe, it, expect, vi } from 'vitest'

import { apiRequest } from '../api/client'
import {
  listAddresses,
  getAddress,
  createAddress,
  updateAddress,
  deleteAddress,
  setDefaultShipping,
  setDefaultBilling,
} from '../api/addresses'

vi.mock('../api/client', () => ({
  apiRequest: vi.fn(),
}))

describe('Addresses API', () => {
  it('fetches all addresses', async () => {
    apiRequest.mockResolvedValue({ addresses: [] })

    const result = await listAddresses()

    expect(apiRequest).toHaveBeenCalledWith('/addresses')
    expect(result).toEqual([])
  })

  it('fetches a single address', async () => {
    apiRequest.mockResolvedValue({ address: { id: 1 } })

    const result = await getAddress(1)

    expect(apiRequest).toHaveBeenCalledWith('/addresses/1')
    expect(result).toEqual({ id: 1 })
  })

  it('creates an address', async () => {
    const params = { full_name: 'Rahul', phone: '9876543210' }
    apiRequest.mockResolvedValue({ address: { id: 2, ...params } })

    const result = await createAddress(params)

    expect(apiRequest).toHaveBeenCalledWith('/addresses', {
      method: 'POST',
      body: JSON.stringify({ address: params }),
    })
    expect(result.id).toBe(2)
  })

  it('updates an address', async () => {
    const params = { city: 'Pune' }
    apiRequest.mockResolvedValue({ address: { id: 3, city: 'Pune' } })

    const result = await updateAddress(3, params)

    expect(apiRequest).toHaveBeenCalledWith('/addresses/3', {
      method: 'PATCH',
      body: JSON.stringify({ address: params }),
    })
    expect(result.city).toBe('Pune')
  })

  it('deletes an address', async () => {
    apiRequest.mockResolvedValue(null)

    await deleteAddress(4)

    expect(apiRequest).toHaveBeenCalledWith('/addresses/4', {
      method: 'DELETE',
    })
  })

  it('sets default shipping', async () => {
    apiRequest.mockResolvedValue({ address: { id: 5, default_shipping: true } })

    const result = await setDefaultShipping(5)

    expect(apiRequest).toHaveBeenCalledWith(
      '/addresses/5/set_default_shipping',
      { method: 'PATCH' },
    )
    expect(result.default_shipping).toBe(true)
  })

  it('sets default billing', async () => {
    apiRequest.mockResolvedValue({ address: { id: 6, default_billing: true } })

    const result = await setDefaultBilling(6)

    expect(apiRequest).toHaveBeenCalledWith(
      '/addresses/6/set_default_billing',
      { method: 'PATCH' },
    )
    expect(result.default_billing).toBe(true)
  })
})
