import { useState, useEffect } from 'react'
import { useParams, useNavigate } from 'react-router-dom'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'

import { getOrder } from '../../api/orders'
import { createPaymentIntent } from '../../api/payments'
import { formatCurrency } from '../../utils/currency'

export default function Payment() {
  const { orderId } = useParams()
  const navigate = useNavigate()

  const [order, setOrder]               = useState(null)
  const [paymentData, setPaymentData]   = useState(null)
  const [loading, setLoading]           = useState(true)
  const [initiating, setInitiating]     = useState(false)
  const [error, setError]               = useState('')

  useEffect(() => {
    let active = true

    async function load() {
      try {
        const o = await getOrder(orderId)
        if (active) setOrder(o)
      } catch (err) {
        if (active) setError(err.message)
      } finally {
        if (active) setLoading(false)
      }
    }

    load()
    return () => { active = false }
  }, [orderId])

  async function handleInitiatePayment() {
    setInitiating(true)
    setError('')
    try {
      const idempotencyKey = `payment-${orderId}-${Date.now()}`
      const data = await createPaymentIntent(orderId, idempotencyKey)
      setPaymentData(data)
    } catch (err) {
      setError(err.message)
    } finally {
      setInitiating(false)
    }
  }

  if (loading) return <div className="container py-4"><Loader /></div>

  if (!order) {
    return <div className="container py-4"><ErrorAlert message={error || 'Order not found'} /></div>
  }

  if (order.payment_status === 'payment_succeeded' || order.order_status === 'confirmed') {
    return (
      <main className="container py-4">
        <div className="card shadow-sm text-center py-5">
          <div className="card-body">
            <div className="text-success fs-1 mb-3">✓</div>
            <h1 className="h3">Payment Successful</h1>
            <p className="text-muted">Your order {order.order_number} has been confirmed.</p>
            <button
              type="button"
              className="btn btn-primary"
              onClick={() => navigate(`/customer/orders/${order.id}`)}
            >
              View Order
            </button>
          </div>
        </div>
      </main>
    )
  }

  return (
    <main className="container py-4">
      <h1 className="h2 mb-4">Complete Payment</h1>

      {error && <ErrorAlert message={error} />}

      <div className="row g-4 justify-content-center">
        <div className="col-md-6">
          <div className="card shadow-sm">
            <div className="card-header"><strong>Order Summary</strong></div>
            <div className="card-body">
              <p className="mb-1">
                <span className="text-muted">Order:</span>{' '}
                <strong>{order.order_number}</strong>
              </p>
              <p className="mb-1">
                <span className="text-muted">Items:</span> {order.items?.length}
              </p>
              <hr />
              <div className="d-flex justify-content-between fw-bold fs-5">
                <span>Amount Due</span>
                <span>{formatCurrency(order.total_amount)}</span>
              </div>
            </div>
          </div>

          {!paymentData ? (
            <div className="mt-3">
              <button
                type="button"
                className="btn btn-primary w-100"
                onClick={handleInitiatePayment}
                disabled={initiating}
              >
                {initiating ? 'Preparing Payment…' : 'Proceed to Pay'}
              </button>
              <p className="text-muted small text-center mt-2">
                Secure payment powered by Stripe (coming in next phase).
              </p>
            </div>
          ) : (
            <div className="card mt-3 shadow-sm">
              <div className="card-body">
                <h3 className="h5 mb-3">Payment Ready</h3>
                <p className="text-muted small">
                  Payment Intent created. Stripe Payment Element will be integrated in the next phase.
                </p>
                <div className="alert alert-info small">
                  <strong>Payment ID:</strong> {paymentData.payment?.id}<br />
                  <strong>Status:</strong> {paymentData.payment?.status}<br />
                  <strong>Reference:</strong> {paymentData.client_secret}
                </div>
                <button
                  type="button"
                  className="btn btn-outline-secondary w-100"
                  onClick={() => navigate(`/customer/orders/${order.id}`)}
                >
                  Back to Order
                </button>
              </div>
            </div>
          )}
        </div>
      </div>
    </main>
  )
}
