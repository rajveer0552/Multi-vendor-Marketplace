import { describe, it, expect } from 'vitest'

import {
  DEFAULT_FILTERS,
  readCatalogueFilters,
  buildCatalogueParams,
  validateCatalogueFilters,
} from '../utils/catalogueFilters'

describe('readCatalogueFilters', () => {
  it('returns default filters', () => {
    expect(
      readCatalogueFilters(new URLSearchParams()),
    ).toEqual(DEFAULT_FILTERS)
  })

  it('reads search from the URL', () => {
    const params = new URLSearchParams('search=shirt')

    expect(readCatalogueFilters(params).search).toBe('shirt')
  })

  it('reads category filters', () => {
    const params = new URLSearchParams('category_id=2')

    expect(readCatalogueFilters(params).category_id).toBe('2')
  })
})

describe('buildCatalogueParams', () => {
  it('ignores default filters', () => {
    expect(
      buildCatalogueParams(DEFAULT_FILTERS).toString(),
    ).toBe('')
  })

  it('builds search parameters', () => {
    const params = buildCatalogueParams({
      ...DEFAULT_FILTERS,
      search: 'cotton shirt',
    })

    expect(params.toString()).toBe('search=cotton+shirt')
  })

  it('includes pagination', () => {
    expect(
      buildCatalogueParams(DEFAULT_FILTERS, 2).toString(),
    ).toBe('page=2')
  })

  it('includes sorting', () => {
    const params = buildCatalogueParams({
      ...DEFAULT_FILTERS,
      sort: 'price_asc',
    })

    expect(params.toString()).toBe('sort=price_asc')
  })
})

describe('validateCatalogueFilters', () => {
  it('accepts empty filters', () => {
    expect(
      validateCatalogueFilters(DEFAULT_FILTERS),
    ).toEqual({})
  })

  it('accepts a valid price range', () => {
    expect(
      validateCatalogueFilters({
        ...DEFAULT_FILTERS,
        min_price: '100',
        max_price: '500',
      }),
    ).toEqual({})
  })

  it('rejects negative minimum prices', () => {
    const errors = validateCatalogueFilters({
      ...DEFAULT_FILTERS,
      min_price: '-10',
    })

    expect(errors.min_price).toBeDefined()
  })

  it('rejects invalid maximum prices', () => {
    const errors = validateCatalogueFilters({
      ...DEFAULT_FILTERS,
      max_price: 'invalid',
    })

    expect(errors.max_price).toBeDefined()
  })

  it('rejects reversed price ranges', () => {
    const errors = validateCatalogueFilters({
      ...DEFAULT_FILTERS,
      min_price: '500',
      max_price: '100',
    })

    expect(errors.max_price).toBeDefined()
  })

  it('rejects excessively long searches', () => {
    const errors = validateCatalogueFilters({
      ...DEFAULT_FILTERS,
      search: 'a'.repeat(101),
    })

    expect(errors.search).toBeDefined()
  })
})