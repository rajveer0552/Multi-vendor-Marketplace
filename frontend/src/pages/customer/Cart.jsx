import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'

import useCart from '../../hooks/useCart'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'

import CartItem from '../../components/cart/CartItem'
import CartSummary from '../../components/cart/CartSummary'

import '../../styles/cart.css'

export default function Cart() {
  const {
    cart,
    loading,
    busy,
    error,
    refreshCart,
    clearItems,
  } = useCart()

  const [confirmClear, setConfirmClear] = useState(false)

  useEffect(() => {
    refreshCart()
  }, [refreshCart])

  async function handleClear() {
    try {
      await clearItems()
      setConfirmClear(false)
    } catch {
      // CartContext exposes the API error.
    }
  }

  if (loading && !cart) {
    return (
      <div className="container py-4">
        <Loader />
      </div>
    )
  }

  return (
    <main className="container py-4">
      <div className="d-flex flex-wrap justify-content-between align-items-center mb-4">
        <div>
          <h1 className="h2">Shopping Cart</h1>

          <p className="text-muted">
            Review and manage your selected products.
          </p>
        </div>

        {cart?.items.length > 0 && (
          <button
            type="button"
            className="btn btn-outline-danger"
            disabled={busy}
            onClick={() => setConfirmClear(true)}
          >
            Clear Cart
          </button>
        )}
      </div>

      {error && <ErrorAlert message={error} />}

      {confirmClear && (
        <div className="alert alert-warning">
          <p>Are you sure you want to remove all cart items?</p>

          <div className="d-flex gap-2">
            <button
              type="button"
              className="btn btn-danger"
              disabled={busy}
              onClick={handleClear}
            >
              Yes, Clear Cart
            </button>

            <button
              type="button"
              className="btn btn-outline-secondary"
              disabled={busy}
              onClick={() => setConfirmClear(false)}
            >
              Cancel
            </button>
          </div>
        </div>
      )}

      {!cart ? (
        <div className="text-center py-4">
          {!loading && (
            <button
              type="button"
              className="btn btn-primary"
              onClick={refreshCart}
            >
              Reload Cart
            </button>
          )}
        </div>
      ) : cart.items.length === 0 ? (
        <div className="card shadow-sm text-center py-5">
          <div className="card-body">
            <h2 className="h3">Your Cart Is Empty</h2>

            <p className="text-muted">
              Explore our marketplace and add products to your cart.
            </p>

            <Link to="/products" className="btn btn-primary">
              Start Shopping
            </Link>
          </div>
        </div>
      ) : (
        <div className="row g-4">
          <div className="col-lg-8">
            {cart.items.map(item => (
              <CartItem
                key={`${item.id}-${item.quantity}`}
                item={item}
              />
            ))}
          </div>

          <div className="col-lg-4">
            <CartSummary cart={cart} />
          </div>
        </div>
      )}
    </main>
  )
}