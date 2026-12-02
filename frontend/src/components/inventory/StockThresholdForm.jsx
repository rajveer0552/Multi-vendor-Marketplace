import { useState } from 'react'

import ErrorAlert from '../common/ErrorAlert'
import {
  validateStockThreshold,
} from '../../utils/inventoryValidators'

export default function StockThresholdForm({
  inventory,
  onSubmit,
}) {
  const [threshold, setThreshold] = useState(
    String(inventory.low_stock_threshold),
  )

  const [error, setError] = useState('')
  const [serverError, setServerError] = useState('')
  const [submitting, setSubmitting] = useState(false)

  async function handleSubmit(event) {
    event.preventDefault()

    setServerError('')

    const validationError = validateStockThreshold(threshold)

    setError(validationError)

    if (validationError) {
      return
    }

    setSubmitting(true)

    try {
      await onSubmit(Number(threshold))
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
          Low-stock Settings
        </h2>

        <p className="text-muted">
          Products are marked as low stock when their
          available quantity reaches this threshold.
        </p>

        {serverError && (
          <ErrorAlert message={serverError} />
        )}

        <form onSubmit={handleSubmit} noValidate>
          <div className="mb-3">
            <label
              htmlFor="low_stock_threshold"
              className="form-label"
            >
              Low-stock Threshold
            </label>

            <input
              id="low_stock_threshold"
              type="number"
              min="0"
              step="1"
              className={`form-control ${
                error ? 'is-invalid' : ''
              }`}
              value={threshold}
              onChange={event => {
                setThreshold(event.target.value)
                setError('')
              }}
              disabled={submitting}
            />

            {error && (
              <div className="invalid-feedback">
                {error}
              </div>
            )}
          </div>

          <button
            type="submit"
            className="btn btn-outline-primary"
            disabled={submitting}
          >
            {submitting ? 'Saving...' : 'Save Threshold'}
          </button>
        </form>
      </div>
    </div>
  )
}