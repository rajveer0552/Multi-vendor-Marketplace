import { useState, useEffect } from 'react'
import { useParams, useNavigate } from 'react-router-dom'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import OrderStatusBadge from '../../components/orders/OrderStatusBadge'

import { getAdminOrder, forceTransitionOrder, updatePaymentStatus } from '../../api/adminOrders'
import { formatCurrency } from '../../utils/currency'

const ORDER_STATUSES = [
  'pending_payment', 'confirmed', 'processing',
  'partially_shipped', 'shipped', 'delivered', 'cancelled', 'expired',
]

const PAYMENT_STATUSES = [
  'payment_pending', 'payment_processing', 'payment_succeeded',
  'payment_failed', 'partially_refunded', 'refunded',
]

export default function AdminOrderDetail() {
  const { id } = useParams()
  const navigate = useNavigate()

  const [order, setOrder]     = useState(null)
  const [loading, setLoading] = useState(true)
  const [busy, setBusy]       = useState(false)
  const [error, setError]     = useState('')

  const [toStatus, setToStatus]           = useState('')
  const [transitionNote, setTransitionNote] = useState('')
  const [newPaymentStatus, setNewPaymentStatus] = useState('')

  useEffect(() => {
    let active = true

    async function load() {
      try {
        const data = await getAdminOrder(id)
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

  async function handleTransition() {
    if (!toStatus) return
    setBusy(true)
    setError('')
    try {
      const updated = await forceTransitionOrder(id, toStatus, transitionNote)
      setOrder(updated)
      setToStatus('')
      setTransitionNote('')
    } catch (err) {
      setError(err.message)
    } finally {
      setBusy(false)
    }
  }

  async function handlePaymentStatusUpdate() {
    if (!newPaymentStatus) return
    setBusy(true)
    setError('')
    try {
      const updated = await updatePaymentStatus(id, newPaymentStatus)
      setOrder(updated)
      setNewPaymentStatus('')
    } catch (err) {
      setError(err.message)
    } finally {
      setBusy(false)
    }
  }

  if (loading) return <div className="container py-4"><Loader /></div>

  if (!order) {
    return <div className="container py-4"><ErrorAlert message={error || 'Order not found'} /></div>
  }

  return (
    <main className="container py-4">
      <button
        type="button"
        className="btn btn-link ps-0 mb-3"
        onClick={() => navigate('/admin/orders')}
      >
        ← Back to Orders
      </button>

      <div className="d-flex flex-wrap justify-content-between align-items-start mb-4 gap-2">
        <div>
          <h1 className="h2 mb-0">{order.order_number}</h1>
          <p className="text-muted small">
            {order.customer?.full_name} — {order.customer?.email}
          </p>
        </div>
        <div className="d-flex gap-2">
          <OrderStatusBadge status={order.order_status} />
          <span className="badge text-bg-secondary text-capitalize">
            {order.payment_status?.replace(/_/g, ' ')}
          </span>
        </div>
      </div>

      {error && <ErrorAlert message={error} />}

      <div className="row g-4">
        {/* Order items and addresses */}
        <div className="col-lg-8">
          <div className="card shadow-sm mb-3">
            <div className="card-header"><strong>Items ({order.items?.length})</strong></div>
            <div className="card-body p-0">
              <table className="table table-hover mb-0">
                <thead className="table-light">
                  <tr>
                    <th>Product</th>
                    <th>SKU</th>
                    <th className="text-end">Price</th>
                    <th className="text-end">Qty</th>
                    <th className="text-end">Total</th>
                  </tr>
                </thead>
                <tbody>
                  {order.items?.map(item => (
                    <tr key={item.id}>
                      <td>{item.product_name}</td>
                      <td className="text-muted small">{item.sku}</td>
                      <td className="text-end">{formatCurrency(item.unit_price)}</td>
                      <td className="text-end">{item.quantity}</td>
                      <td className="text-end">{formatCurrency(item.line_total)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* Vendor orders */}
          {order.vendor_orders?.length > 0 && (
            <div className="card shadow-sm mb-3">
              <div className="card-header"><strong>Vendor Suborders</strong></div>
              <div className="card-body p-0">
                <table className="table table-hover mb-0">
                  <thead className="table-light">
                    <tr>
                      <th>Vendor ID</th>
                      <th>Subtotal</th>
                      <th>Earnings</th>
                      <th>Status</th>
                      <th>Tracking</th>
                    </tr>
                  </thead>
                  <tbody>
                    {order.vendor_orders.map(vo => (
                      <tr key={vo.id}>
                        <td className="small">{vo.vendor_profile_id}</td>
                        <td>{formatCurrency(vo.subtotal)}</td>
                        <td>{formatCurrency(vo.vendor_earnings)}</td>
                        <td>
                          <span className="badge text-bg-secondary text-capitalize">
                            {vo.fulfilment_status}
                          </span>
                        </td>
                        <td className="small">{vo.tracking_number || '—'}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* Status history */}
          {order.status_history?.length > 0 && (
            <div className="card shadow-sm">
              <div className="card-header"><strong>Status History</strong></div>
              <ul className="list-group list-group-flush">
                {order.status_history.map((h, i) => (
                  <li key={i} className="list-group-item py-2 small">
                    <span className="text-capitalize fw-semibold">
                      {h.to_status.replace(/_/g, ' ')}
                    </span>
                    <span className="text-muted"> — {h.event}</span>
                    {h.actor_email && <span className="text-muted"> by {h.actor_email}</span>}
                    <br />
                    <span className="text-muted">
                      {new Date(h.created_at).toLocaleString('en-IN')}
                    </span>
                  </li>
                ))}
              </ul>
            </div>
          )}
        </div>

        {/* Summary and admin actions */}
        <div className="col-lg-4">
          {/* Financial summary */}
          <div className="card shadow-sm mb-3">
            <div className="card-header"><strong>Financial Summary</strong></div>
            <div className="card-body">
              <div className="d-flex justify-content-between mb-1">
                <span>Subtotal</span><span>{formatCurrency(order.subtotal)}</span>
              </div>
              <div className="d-flex justify-content-between mb-1 text-muted small">
                <span>Shipping</span><span>{formatCurrency(order.shipping_amount)}</span>
              </div>
              <div className="d-flex justify-content-between mb-1 text-muted small">
                <span>Tax</span><span>{formatCurrency(order.tax_amount)}</span>
              </div>
              <hr />
              <div className="d-flex justify-content-between fw-bold">
                <span>Total</span><span>{formatCurrency(order.total_amount)}</span>
              </div>
            </div>
          </div>

          {/* Force transition */}
          <div className="card shadow-sm mb-3">
            <div className="card-header"><strong>Force Status Transition</strong></div>
            <div className="card-body">
              <select
                className="form-select form-select-sm mb-2"
                value={toStatus}
                onChange={e => setToStatus(e.target.value)}
                disabled={busy}
              >
                <option value="">Select new status</option>
                {ORDER_STATUSES.map(s => (
                  <option key={s} value={s}>{s.replace(/_/g, ' ')}</option>
                ))}
              </select>
              <textarea
                className="form-control form-control-sm mb-2"
                rows={2}
                placeholder="Admin note (optional)"
                value={transitionNote}
                onChange={e => setTransitionNote(e.target.value)}
                disabled={busy}
              />
              <button
                type="button"
                className="btn btn-sm btn-warning w-100"
                onClick={handleTransition}
                disabled={busy || !toStatus}
              >
                {busy ? 'Applying…' : 'Force Transition'}
              </button>
            </div>
          </div>

          {/* Update payment status */}
          <div className="card shadow-sm">
            <div className="card-header"><strong>Update Payment Status</strong></div>
            <div className="card-body">
              <select
                className="form-select form-select-sm mb-2"
                value={newPaymentStatus}
                onChange={e => setNewPaymentStatus(e.target.value)}
                disabled={busy}
              >
                <option value="">Select payment status</option>
                {PAYMENT_STATUSES.map(s => (
                  <option key={s} value={s}>{s.replace(/_/g, ' ')}</option>
                ))}
              </select>
              <button
                type="button"
                className="btn btn-sm btn-secondary w-100"
                onClick={handlePaymentStatusUpdate}
                disabled={busy || !newPaymentStatus}
              >
                {busy ? 'Updating…' : 'Update Payment Status'}
              </button>
            </div>
          </div>
        </div>
      </div>
    </main>
  )
}
