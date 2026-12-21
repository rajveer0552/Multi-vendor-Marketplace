import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import OrderStatusBadge from '../../components/orders/OrderStatusBadge'

import { listOrders } from '../../api/orders'
import { formatCurrency } from '../../utils/currency'

export default function Orders() {
  const [orders, setOrders] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function load() {
      try {
        const data = await listOrders()
        if (active) setOrders(data)
      } catch (err) {
        if (active) setError(err.message)
      } finally {
        if (active) setLoading(false)
      }
    }

    load()
    return () => { active = false }
  }, [])

  if (loading) return <div className="container py-4"><Loader /></div>

  return (
    <main className="container py-4">
      <h1 className="h2 mb-4">My Orders</h1>

      {error && <ErrorAlert message={error} />}

      {orders.length === 0 ? (
        <div className="card shadow-sm text-center py-5">
          <div className="card-body">
            <h2 className="h4">No Orders Yet</h2>
            <p className="text-muted">Start shopping to place your first order.</p>
            <Link to="/products" className="btn btn-primary">Browse Products</Link>
          </div>
        </div>
      ) : (
        <div className="d-flex flex-column gap-3">
          {orders.map(order => (
            <div key={order.id} className="card shadow-sm">
              <div className="card-body">
                <div className="d-flex flex-wrap justify-content-between align-items-center gap-2">
                  <div>
                    <p className="mb-0 fw-semibold">{order.order_number}</p>
                    <p className="mb-0 text-muted small">
                      {new Date(order.created_at).toLocaleDateString('en-IN')}
                    </p>
                  </div>
                  <div className="d-flex gap-2 align-items-center">
                    <OrderStatusBadge status={order.order_status} />
                    <span className="fw-bold">{formatCurrency(order.total_amount)}</span>
                    <Link
                      to={`/customer/orders/${order.id}`}
                      className="btn btn-sm btn-outline-primary"
                    >
                      View
                    </Link>
                  </div>
                </div>
                <div className="mt-2 d-flex flex-wrap gap-2">
                  {order.items.slice(0, 3).map(item => (
                    <span key={item.id} className="badge text-bg-light border">
                      {item.product_name} × {item.quantity}
                    </span>
                  ))}
                  {order.items.length > 3 && (
                    <span className="badge text-bg-light border">
                      +{order.items.length - 3} more
                    </span>
                  )}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </main>
  )
}
