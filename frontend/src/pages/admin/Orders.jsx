import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import OrderStatusBadge from '../../components/orders/OrderStatusBadge'

import { listAdminOrders } from '../../api/adminOrders'
import { formatCurrency } from '../../utils/currency'

const ORDER_STATUSES = [
  'pending_payment', 'confirmed', 'processing',
  'partially_shipped', 'shipped', 'delivered', 'cancelled', 'expired',
]

const PAYMENT_STATUSES = [
  'payment_pending', 'payment_processing', 'payment_succeeded',
  'payment_failed', 'partially_refunded', 'refunded',
]

export default function AdminOrders() {
  const [orders, setOrders]           = useState([])
  const [loading, setLoading]         = useState(true)
  const [error, setError]             = useState('')
  const [orderStatus, setOrderStatus] = useState('')
  const [paymentStatus, setPaymentStatus] = useState('')

  useEffect(() => {
    let active = true

    async function load() {
      setLoading(true)
      setError('')
      try {
        const filters = {}
        if (orderStatus) filters.order_status = orderStatus
        if (paymentStatus) filters.payment_status = paymentStatus
        const data = await listAdminOrders(filters)
        if (active) setOrders(data)
      } catch (err) {
        if (active) setError(err.message)
      } finally {
        if (active) setLoading(false)
      }
    }

    load()
    return () => { active = false }
  }, [orderStatus, paymentStatus])

  return (
    <main className="container py-4">
      <h1 className="h2 mb-4">Order Management</h1>

      {/* Filters */}
      <div className="row g-2 mb-4">
        <div className="col-sm-4">
          <select
            className="form-select"
            value={orderStatus}
            onChange={e => setOrderStatus(e.target.value)}
          >
            <option value="">All Order Statuses</option>
            {ORDER_STATUSES.map(s => (
              <option key={s} value={s}>{s.replace(/_/g, ' ')}</option>
            ))}
          </select>
        </div>
        <div className="col-sm-4">
          <select
            className="form-select"
            value={paymentStatus}
            onChange={e => setPaymentStatus(e.target.value)}
          >
            <option value="">All Payment Statuses</option>
            {PAYMENT_STATUSES.map(s => (
              <option key={s} value={s}>{s.replace(/_/g, ' ')}</option>
            ))}
          </select>
        </div>
      </div>

      {error && <ErrorAlert message={error} />}

      {loading ? (
        <Loader />
      ) : orders.length === 0 ? (
        <div className="card shadow-sm text-center py-5">
          <div className="card-body">
            <h2 className="h4">No Orders Found</h2>
            <p className="text-muted">Try adjusting your filters.</p>
          </div>
        </div>
      ) : (
        <div className="table-responsive">
          <table className="table table-hover">
            <thead className="table-dark">
              <tr>
                <th>Order #</th>
                <th>Customer</th>
                <th>Total</th>
                <th>Order Status</th>
                <th>Payment</th>
                <th>Date</th>
                <th></th>
              </tr>
            </thead>
            <tbody>
              {orders.map(order => (
                <tr key={order.id}>
                  <td className="fw-semibold">{order.order_number}</td>
                  <td>
                    <small>
                      <p className="mb-0">{order.customer?.full_name}</p>
                      <span className="text-muted">{order.customer?.email}</span>
                    </small>
                  </td>
                  <td>{formatCurrency(order.total_amount)}</td>
                  <td><OrderStatusBadge status={order.order_status} /></td>
                  <td>
                    <span className="badge text-bg-secondary text-capitalize">
                      {order.payment_status?.replace(/_/g, ' ')}
                    </span>
                  </td>
                  <td className="small text-muted">
                    {new Date(order.created_at).toLocaleDateString('en-IN')}
                  </td>
                  <td>
                    <Link
                      to={`/admin/orders/${order.id}`}
                      className="btn btn-sm btn-outline-primary"
                    >
                      View
                    </Link>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </main>
  )
}
