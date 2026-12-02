import { Link } from 'react-router-dom'

export default function CartSummary({ cart }) {
  const subtotal = new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: cart.currency || 'INR',
  }).format(Number(cart.subtotal))

  return (
    <aside className="card shadow-sm">
      <div className="card-body">
        <h2 className="h5 mb-4">Order Summary</h2>

        <div className="d-flex justify-content-between mb-3">
          <span>Products</span>
          <span>{cart.item_count}</span>
        </div>

        <div className="d-flex justify-content-between mb-3">
          <span>Total Quantity</span>
          <span>{cart.total_quantity}</span>
        </div>

        <div className="d-flex justify-content-between mb-3">
          <span>Subtotal</span>
          <span>{subtotal}</span>
        </div>

        <hr />

        <div className="d-flex justify-content-between fw-bold fs-5">
          <span>Cart Total</span>
          <span>{subtotal}</span>
        </div>

        {!cart.checkout_eligible && (
          <div className="alert alert-warning mt-3">
            Please resolve unavailable products before checkout.
          </div>
        )}

        <p className="small text-muted mt-3">
          Shipping and applicable taxes will be calculated
          during checkout.
        </p>

        <div className="alert alert-light border small">
          Checkout functionality will be available in the
          next development phase.
        </div>

        <Link
          to="/products"
          className="btn btn-outline-primary w-100"
        >
          Continue Shopping
        </Link>
      </div>
    </aside>
  )
}