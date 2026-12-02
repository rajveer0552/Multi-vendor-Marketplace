import { useState } from 'react'

import {
  DEFAULT_FILTERS,
  SORT_OPTIONS,
  validateCatalogueFilters,
} from '../../utils/catalogueFilters'

export default function CatalogueFilters({
  filters,
  categories,
  vendors,
  onApply,
}) {
  const [values, setValues] = useState({ ...filters })
  const [errors, setErrors] = useState({})

  function handleChange(event) {
    const { name, value } = event.target

    setValues(previous => ({
      ...previous,
      [name]: value,
    }))

    setErrors(previous => ({
      ...previous,
      [name]: '',
    }))
  }

  function handleSubmit(event) {
    event.preventDefault()

    const validationErrors = validateCatalogueFilters(values)

    setErrors(validationErrors)

    if (Object.keys(validationErrors).length > 0) {
      return
    }

    onApply(values)
  }

  function handleReset() {
    setValues({ ...DEFAULT_FILTERS })
    setErrors({})
    onApply({ ...DEFAULT_FILTERS })
  }

  function renderInput(name, label, type = 'text') {
    return (
      <div className="mb-3">
        <label htmlFor={name} className="form-label">
          {label}
        </label>

        <input
          id={name}
          name={name}
          type={type}
          min={type === 'number' ? '0' : undefined}
          step={type === 'number' ? '0.01' : undefined}
          maxLength={name === 'search' ? 100 : undefined}
          value={values[name]}
          onChange={handleChange}
          className={`form-control ${errors[name] ? 'is-invalid' : ''}`}
        />

        {errors[name] && (
          <div className="invalid-feedback">
            {errors[name]}
          </div>
        )}
      </div>
    )
  }

  return (
    <aside className="card shadow-sm catalogue-filters">
      <div className="card-body">
        <h2 className="h5 mb-4">Search & Filters</h2>

        <form onSubmit={handleSubmit} noValidate>
          {renderInput('search', 'Search Products')}

          <div className="mb-3">
            <label htmlFor="category_id" className="form-label">
              Category
            </label>

            <select
              id="category_id"
              name="category_id"
              value={values.category_id}
              onChange={handleChange}
              className="form-select"
            >
              <option value="">All Categories</option>

              {categories.map(category => (
                <option key={category.id} value={category.id}>
                  {category.name}
                </option>
              ))}
            </select>
          </div>

          <div className="mb-3">
            <label htmlFor="vendor_id" className="form-label">
              Vendor
            </label>

            <select
              id="vendor_id"
              name="vendor_id"
              value={values.vendor_id}
              onChange={handleChange}
              className="form-select"
            >
              <option value="">All Vendors</option>

              {vendors.map(vendor => (
                <option key={vendor.id} value={vendor.id}>
                  {vendor.store_name}
                </option>
              ))}
            </select>
          </div>

          {renderInput('min_price', 'Minimum Price (₹)', 'number')}
          {renderInput('max_price', 'Maximum Price (₹)', 'number')}

          <div className="mb-3">
            <label htmlFor="availability" className="form-label">
              Availability
            </label>

            <select
              id="availability"
              name="availability"
              value={values.availability}
              onChange={handleChange}
              className="form-select"
            >
              <option value="">All Products</option>
              <option value="in_stock">Available Products</option>
            </select>
          </div>

          <div className="mb-4">
            <label htmlFor="sort" className="form-label">
              Sort By
            </label>

            <select
              id="sort"
              name="sort"
              value={values.sort}
              onChange={handleChange}
              className="form-select"
            >
              {SORT_OPTIONS.map(option => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>

          <div className="d-grid gap-2">
            <button type="submit" className="btn btn-primary">
              Apply Filters
            </button>

            <button
              type="button"
              className="btn btn-outline-secondary"
              onClick={handleReset}
            >
              Clear Filters
            </button>
          </div>
        </form>
      </div>
    </aside>
  )
}