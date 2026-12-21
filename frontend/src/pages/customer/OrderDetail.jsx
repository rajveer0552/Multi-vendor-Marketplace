import { useState, useEffect } from 'react'
import { useParams, useNavigate } from 'react-router-dom'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import OrderStatusBadge from '../../components/orders/OrderStatusBadge'

import { getOrder, cancelOrder } from '../../api/orders'
import { formatCurrency } from '../../utils/currency'

export default function OrderDetail() {
  const { id } = useParams()
  const navigate = useNavigate()

  const [order, setOrder]           = useState(null)
  const [loading, setLoading]       = useState(true)
  const [cancelling, setCancelling] = useState(false)
  const [error, setError]           = useState('')
  const [confirmCancel, setConfirmCancel] = useState(false)

  useEffect(() => {
    let active = true

    async function load() {
      try {
        const data = await getOrder(id)
        if (active) setOrder(data)
      } catch (err) {
        if (active) setError(err.message)
      } finally {
        if (active) setLoading(false)
      }
    }

    load()
    return () => { active = false }
  }, [id])

  async function handleCancel() {
    setCancelling(true)
    setError('')
    try {
      const updated = await cancelOrder(id)
      setOrder(updated)
      setConfirmCancel(false)
    } catch (err) {
      setError(err.message)
    } finally {
      setCancelling(false)
    }
  }

  const isCancellable = order && ['pending_payment', 'confirmed'].includes(order.order_status)

  if (loading) return <div className="container py-4"><Loader /></div>

  if (!order) {
    return (
      <div className="container py-4">
        <ErrorAlert message={error || 'Order not found'} />
      </div>
    )
  }

  return (
    <main className="container py-4">
      <button
        type="button"
        className="btn btn-link ps-0 mb-3"
        onClick={() => navigate('/customer/orders')}
      >
        ← Back to Orders
      </button>

      <div className="d-flex flex-wrap justify-content-between align-items-start mb-4 gap-2">
        <div>
          <h1 className="h2 mb-0">{order.order_number}</h1>
          <p className="text-muted">
            Placed {new Date(order.created_at).toLocaleDateString('en-IN')}
          </p>
        </div>
        <div className="d-flex gap-2 align-items-center">
          <OrderStatusBadge status={order.order_status} />
          {order.order_status === 'pending_payment' && (
            <button
              type="button"
              className="btn btn-sm btn-success"
              onClick={() => navigate(`/customer/orders/${order.id}/payment`)}
            >
              Pay Now
            </button>
          )}
          {isCancellable && !confirmCancel && (
            <button
              type="button"
              className="btn btn-sm btn-outline-danger"
              onClick={() => setConfirmCancel(true)}
            >
              Cancel Order
            </button>
          )}
        </div>
      </div>

      {error && <ErrorAlert message={error} />}

      {confirmCancel && (
        <div className="alert alert-warning mb-4">
          <p>Cancel this order? This cannot be undone.</p>
          <div className="d-flex gap-2">
            <button
              type="button"
              className="btn btn-sm btn-danger"
              onClick={handleCancel}
              disabled={cancelling}
            >
              {cancelling ? 'Cancelling…' : 'Yes, Cancel Order'}
            </button>
            <button
              type="button"
              className="btn btn-sm btn-outline-secondary"
              onClick={() => setConfirmCancel(false)}
              disabled={cancelling}
            >
              Keep Order
            </button>
          </div>
        </div>
      )}

      <div className="row g-4">
        {/* Order items */}
        <div className="col-lg-8">
          <div className="card shadow-sm mb-3">
            <div className="card-header"><strong>Items</strong></div>
            <div className="card-body p-0">
              <table className="table table-hover mb-0">
                <thead className="table-light">
                  <tr>
                    <th>Product</th>
                    <th className="text-end">Unit Price</th>
                    <th className="text-end">Qty</th>
                    <th className="text-end">Total</th>
                  </tr>
                </thead>
                <tbody>
                  {order.items.map(item => (
                    <tr key={item.id}>
                      <td>
                        <p className="mb-0">{item.product_name}</p>
                        <small className="text-muted">{item.sku}</small>
                      </td>
                      <td className="text-end">{formatCurrency(item.unit_price)}</td>
                      <td className="text-end">{item.quantity}</td>
                      <td className="text-end">{formatCurrency(item.line_total)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* Addresses */}
          <div className="row g-3">
            <div className="col-md-6">
              <div className="card shadow-sm h-100">
                <div className="card-header"><strong>Shipping Address</strong></div>
                <div className="card-body small">
                  <AddressBlock address={order.shipping_address} />
                </div>
              </div>
            </div>
            <div className="col-md-6">
              <div className="card shadow-sm h-100">
                <div className="card-header"><strong>Billing Address</strong></div>
                <div className="card-body small">
                  <AddressBlock address={order.billing_address} />
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Summary + timeline */}
        <div className="col-lg-4">
          <div className="card shadow-sm mb-3">
            <div className="card-header"><strong>Payment Summary</strong></div>
            <div className="card-body">
              <div className="d-flex justify-content-between mb-1">
                <span>Subtotal</span>
                <span>{formatCurrency(order.subtotal)}</span>
              </div>
              <div className="d-flex justify-content-between mb-1 text-muted small">
                <span>Shipping</span>
                <span>{formatCurrency(order.shipping_amount)}</span>
              </div>
              <div className="d-flex justify-content-between mb-1 text-muted small">
                <span>GST</span>
                <span>{formatCurrency(order.tax_amount)}</span>
              </div>
              <hr />
              <div className="d-flex justify-content-between fw-bold">
                <span>Total</span>
                <span>{formatCurrency(order.total_amount)}</span>
              </div>
              <div className="mt-2">
                <small className="text-muted">
                  Payment: <span className="text-capitalize">{order.payment_status?.replace(/_/g, ' ')}</span>
                </small>
              </div>
            </div>
          </div>

          {order.status_history?.length > 0 && (
            <div className="card shadow-sm">
              <div className="card-header"><strong>Order Timeline</strong></div>
              <div className="card-body p-0">
                <ul className="list-group list-group-flush">
                  {order.status_history.map((h, i) => (
                    <li key={i} className="list-group-item py-2 small">
                      <span className="text-capitalize fw-semibold">
                        {h.to_status.replace(/_/g, ' ')}
                      </span>
                      <br />
                      <span className="text-muted">
                        {new Date(h.created_at).toLocaleString('en-IN')}
                      </span>
                    </li>
                  ))}
                </ul>
              </div>
            </div>
          )}
        </div>
      </div>
    </main>
  )
}

function AddressBlock({ address }) {
  if (!address) return null
  return (
    <>
      <p className="mb-0 fw-semibold">{address.full_name}</p>
      <p className="mb-0">{address.address_line_1}</p>
      {address.address_line_2 && <p className="mb-0">{address.address_line_2}</p>}
      <p className="mb-0">{address.city}, {address.state} {address.postal_code}</p>
      <p className="mb-0 text-muted">{address.phone}</p>
    </>
  )
}
