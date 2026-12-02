import { useState } from 'react'

import ErrorAlert from '../common/ErrorAlert'

import {
  INITIAL_ADJUSTMENT_VALUES,
  validateStockAdjustment,
  sanitizeStockAdjustment,
} from '../../utils/inventoryValidators'

export default function StockAdjustmentForm({
  inventory,
  onSubmit,
}) {
  const [values, setValues] = useState({
    ...INITIAL_ADJUSTMENT_VALUES,
  })

  const [errors, setErrors] = useState({})
  const [serverError, setServerError] = useState('')
  const [submitting, setSubmitting] = useState(false)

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

  async function handleSubmit(event) {
    event.preventDefault()

    setServerError('')

    const validationErrors = validateStockAdjustment(
      values,
      inventory.available_quantity,
    )

    setErrors(validationErrors)

    if (Object.keys(validationErrors).length > 0) {
      return
    }

    setSubmitting(true)

    try {
      await onSubmit(sanitizeStockAdjustment(values))

      setValues({
        ...INITIAL_ADJUSTMENT_VALUES,
      })
    } catch (error) {
      setServerError(error.message)
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <div className="card shadow-sm h-100">
      <div className="card-body">
        <h2 className="h5 mb-3">
          Adjust Stock
        </h2>

        <p className="text-muted">
          Available stock: {inventory.available_quantity}
        </p>

        {serverError && (
          <ErrorAlert message={serverError} />
        )}

        <form onSubmit={handleSubmit} noValidate>
          <div className="mb-3">
            <label
              htmlFor="movement_type"
              className="form-label"
            >
              Movement Type
            </label>

            <select
              id="movement_type"
              name="movement_type"
              className={`form-select ${
                errors.movement_type ? 'is-invalid' : ''
              }`}
              value={values.movement_type}
              onChange={handleChange}
              disabled={submitting}
            >
              <option value="stock_in">
                Add Stock
              </option>

              <option value="stock_out">
                Remove Stock
              </option>
            </select>

            {errors.movement_type && (
              <div className="invalid-feedback">
                {errors.movement_type}
              </div>
            )}
          </div>

          <div className="mb-3">
            <label
              htmlFor="stock_quantity"
              className="form-label"
            >
              Quantity
            </label>

            <input
              id="stock_quantity"
              name="quantity"
              type="number"
              min="1"
              step="1"
              className={`form-control ${
                errors.quantity ? 'is-invalid' : ''
              }`}
              value={values.quantity}
              onChange={handleChange}
              disabled={submitting}
            />

            {errors.quantity && (
              <div className="invalid-feedback">
                {errors.quantity}
              </div>
            )}
          </div>

          <div className="mb-3">
            <label
              htmlFor="stock_reason"
              className="form-label"
            >
              Reason
            </label>

            <textarea
              id="stock_reason"
              name="reason"
              rows="3"
              maxLength={500}
              className={`form-control ${
                errors.reason ? 'is-invalid' : ''
              }`}
              placeholder="Example: New warehouse stock"
              value={values.reason}
              onChange={handleChange}
              disabled={submitting}
            />

            {errors.reason && (
              <div className="invalid-feedback">
                {errors.reason}
              </div>
            )}
          </div>

          <button
            type="submit"
            className="btn btn-primary"
            disabled={submitting}
          >
            {submitting ? 'Updating Stock...' : 'Update Stock'}
          </button>
        </form>
      </div>
    </div>
  )
}