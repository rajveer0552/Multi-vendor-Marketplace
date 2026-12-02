import { describe, it, expect, vi } from 'vitest'

import { apiRequest } from '../api/client'

import {
  getCatalogueProducts,
  getCatalogueProduct,
  getCatalogueCategories,
  getCatalogueVendors,
} from '../api/catalogue'

vi.mock('../api/client', () => ({
  apiRequest: vi.fn(),
}))

describe('Catalogue API', () => {
  it('fetches public products', async () => {
    await getCatalogueProducts()

    expect(apiRequest).toHaveBeenCalledWith(
      '/catalogue/products',
    )
  })

  it('passes search parameters', async () => {
    await getCatalogueProducts({ search: 'cotton shirt' })

    expect(apiRequest).toHaveBeenCalledWith(
      '/catalogue/products?search=cotton+shirt',
    )
  })

  it('passes category and price filters', async () => {
    await getCatalogueProducts({
      category_id: 1,
      min_price: 100,
      max_price: 500,
    })

    expect(apiRequest).toHaveBeenCalledWith(
      '/catalogue/products?category_id=1&min_price=100&max_price=500',
    )
  })

  it('ignores empty filters', async () => {
    await getCatalogueProducts({
      search: '',
      category_id: '',
    })

    expect(apiRequest).toHaveBeenCalledWith(
      '/catalogue/products',
    )
  })

  it('fetches product details', async () => {
    await getCatalogueProduct(1)

    expect(apiRequest).toHaveBeenCalledWith(
      '/catalogue/products/1',
    )
  })

  it('fetches categories', async () => {
    await getCatalogueCategories()

    expect(apiRequest).toHaveBeenCalledWith(
      '/catalogue/categories',
    )
  })

  it('fetches vendors', async () => {
    await getCatalogueVendors()

    expect(apiRequest).toHaveBeenCalledWith(
      '/catalogue/vendors',
    )
  })
})