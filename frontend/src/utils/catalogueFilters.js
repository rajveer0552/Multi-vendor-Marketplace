export const DEFAULT_FILTERS = {
  search: '',
  category_id: '',
  vendor_id: '',
  min_price: '',
  max_price: '',
  availability: '',
  sort: 'newest',
}

export const SORT_OPTIONS = [
  { value: 'newest', label: 'Newest First' },
  { value: 'price_asc', label: 'Price: Low to High' },
  { value: 'price_desc', label: 'Price: High to Low' },
  { value: 'name_asc', label: 'Name: A to Z' },
  { value: 'name_desc', label: 'Name: Z to A' },
]

export function readCatalogueFilters(searchParams) {
  const filters = { ...DEFAULT_FILTERS }

  Object.keys(filters).forEach(key => {
    if (searchParams.has(key)) {
      filters[key] = searchParams.get(key)
    }
  })

  return filters
}

export function buildCatalogueParams(filters, page = 1) {
  const params = new URLSearchParams()

  Object.keys(DEFAULT_FILTERS).forEach(key => {
    const value = String(filters[key] ?? '').trim()

    if (value && value !== DEFAULT_FILTERS[key]) {
      params.set(key, value)
    }
  })

  if (page > 1) {
    params.set('page', String(page))
  }

  return params
}

export function validateCatalogueFilters(filters) {
  const errors = {}

  const min = filters.min_price.trim()
  const max = filters.max_price.trim()

  const validPrice = value => (
    /^\d{1,10}(\.\d{1,2})?$/.test(value)
  )

  if (min && !validPrice(min)) {
    errors.min_price = 'Enter a valid minimum price'
  }

  if (max && !validPrice(max)) {
    errors.max_price = 'Enter a valid maximum price'
  }

  if (
    min &&
    max &&
    !errors.min_price &&
    !errors.max_price &&
    Number(min) > Number(max)
  ) {
    errors.max_price = 'Maximum price must be greater than or equal to minimum price'
  }

  if (filters.search.trim().length > 100) {
    errors.search = 'Search cannot exceed 100 characters'
  }

  return errors
}