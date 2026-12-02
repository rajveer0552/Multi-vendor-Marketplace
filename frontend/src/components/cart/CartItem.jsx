import { useState } from 'react'
import { Link } from 'react-router-dom'

import useCart from '../../hooks/useCart'

import {
  validateCartQuantity,
} from '../../utils/cartValidators'

function formatPrice(amount, currency = 'INR') {
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency,
  }).format(Number(amount))
}

export default function CartItem({ item }) {
  const { updateItem, removeItem, busy } = useCart()

  const [quantity, setQuantity] = useState(
    String(item.quantity),
  )

  const [error, setError] = useState('')

  const { product } = item

  async function handleUpdate(event) {
    event.preventDefault()

    const validationError = validateCartQuantity(
      quantity,
      item.available_quantity,
    )

    setError(validationError)

    if (validationError) {
      return
    }

    try {
      await updateItem(item.id, Number(quantity))
    } catch (error) {
      setError(error.message)
    }
  }

  async function handleRemove() {
    setError('')

    try {
      await removeItem(item.id)
    } catch (error) {
      setError(error.message)
    }
  }

  return (
    <article className="card shadow-sm mb-3">
      <div className="card-body">
        <div className="row g-3 align-items-center">
          <div className="col-4 col-md-2">
            {product.image_url ? (
              <img
                src={product.image_url}
                alt={product.name}
                className="cart-product-image"
              />
            ) : (
              <div className="cart-image-placeholder">
                No Image
              </div>
            )}
          </div>

          <div className="col-8 col-md-4">
            <Link
              to={`/products/${product.id}`}
              className="h5 text-decoration-none"
            >
              {product.name}
            </Link>

            <p className="small text-muted mb-1">
              Sold by {product.store_name}
            </p>

            <p className="small text-muted mb-1">
              SKU: {product.sku}
            </p>

            <p className="fw-semibold mb-0">
              {formatPrice(item.unit_price, product.currency)}
            </p>
          </div>

          <div className="col-md-3">
            <form onSubmit={handleUpdate} noValidate>
              <label
                htmlFor={`quantity-${item.id}`}
                className="form-label"
              >
                Quantity
              </label>

              <div className="input-group">
                <button
                  type="button"
                  className="btn btn-outline-secondary"
                  disabled={busy || Number(quantity) <= 1}
                  onClick={() => {
                    setQuantity(String(Number(quantity) - 1))
                  }}
                  aria-label="Decrease quantity"
                >
                  −
                </button>

                <input
                  id={`quantity-${item.id}`}
                  type="number"
                  min="1"
                  max={Math.min(item.available_quantity, 999)}
                  step="1"
                  value={quantity}
                  disabled={busy}
                  className="form-control text-center"
                  onChange={event => {
                    setQuantity(event.target.value)
                    setError('')
                  }}
                />

                <button
                  type="button"
                  className="btn btn-outline-secondary"
                  disabled={
                    busy ||
                    Number(quantity) >=
                      Math.min(item.available_quantity, 999)
                  }
                  onClick={() => {
                    setQuantity(String(Number(quantity) + 1))
                  }}
                  aria-label="Increase quantity"
                >
                  +
                </button>
              </div>

              <button
                type="submit"
                className="btn btn-outline-primary btn-sm mt-2"
                disabled={
                  busy ||
                  Number(quantity) === item.quantity
                }
              >
                Update Quantity
              </button>
            </form>
          </div>

          <div className="col-md-3 text-md-end">
            <p className="fw-bold mb-2">
              {formatPrice(item.subtotal, product.currency)}
            </p>

            <button
              type="button"
              className="btn btn-outline-danger btn-sm"
              disabled={busy}
              onClick={handleRemove}
            >
              Remove
            </button>
          </div>
        </div>

        {!item.available && (
          <div className="alert alert-warning mt-3 mb-0">
            {item.availability_error}
          </div>
        )}

        {error && (
          <div className="alert alert-danger mt-3 mb-0" role="alert">
            {error}
          </div>
        )}
      </div>
    </article>
  )
}