import { useState, useEffect } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { loadStripe } from '@stripe/stripe-js'
import { Elements } from '@stripe/react-stripe-js'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import StripePaymentForm from '../../components/payments/StripePaymentForm'

import { getOrder } from '../../api/orders'
import { getStripeConfig, createPaymentIntent } from '../../api/payments'
import { formatCurrency } from '../../utils/currency'

export default function Payment() {
  const { orderId } = useParams()
  const navigate = useNavigate()

  const [order, setOrder]               = useState(null)
  const [stripePromise, setStripePromise] = useState(null)
  const [clientSecret, setClientSecret]   = useState(null)
  const [loading, setLoading]             = useState(true)
  const [error, setError]                 = useState('')

  // Load order and initialize payment intent
  useEffect(() => {
    let active = true

    async function init() {
      try {
        const [orderData, configData] = await Promise.all([
          getOrder(orderId),
          getStripeConfig(),
        ])

        if (!active) return

        setOrder(orderData)

        // Already paid
        if (
          orderData.payment_status === 'payment_succeeded' ||
          orderData.order_status === 'confirmed'
        ) {
          return
        }

        // Load Stripe.js with publishable key
        if (configData.publishable_key) {
          setStripePromise(loadStripe(configData.publishable_key))
        }

        // Create payment intent
        const idempotencyKey = `payment-${orderId}-init`
        const paymentData = await createPaymentIntent(orderId, idempotencyKey)
        if (active) setClientSecret(paymentData.client_secret)
      } catch (err) {
        if (active) setError(err.message)
      } finally {
        if (active) setLoading(false)
      }
    }

    init()
    return () => { active = false }
  }, [orderId])

  function handlePaymentSuccess() {
    navigate(`/customer/orders/${orderId}`)
  }

  function handlePaymentError(msg) {
    setError(msg)
  }

  if (loading) return <div className="container py-4"><Loader /></div>

  if (!order) {
    return <div className="container py-4"><ErrorAlert message={error || 'Order not found'} /></div>
  }

  // Already paid
  if (
    order.payment_status === 'payment_succeeded' ||
    order.order_status === 'confirmed'
  ) {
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
          {/* Order summary card */}
          <div className="card shadow-sm mb-3">
            <div className="card-header"><strong>Order Summary</strong></div>
            <div className="card-body">
              <p className="mb-1">
                <span className="text-muted">Order:</span>{' '}
                <strong>{order.order_number}</strong>
              </p>
              <p className="mb-0">
                <span className="text-muted">Items:</span> {order.items?.length}
              </p>
              <hr />
              <div className="d-flex justify-content-between fw-bold fs-5">
                <span>Amount Due</span>
                <span>{formatCurrency(order.total_amount)}</span>
              </div>
            </div>
          </div>

          {/* Stripe Payment Element */}
          {clientSecret && stripePromise ? (
            <div className="card shadow-sm">
              <div className="card-header"><strong>Card Details</strong></div>
              <div className="card-body">
                <Elements
                  stripe={stripePromise}
                  options={{
                    clientSecret,
                    appearance: { theme: 'stripe' },
                  }}
                >
                  <StripePaymentForm
                    amount={order.total_amount}
                    onSuccess={handlePaymentSuccess}
                    onError={handlePaymentError}
                  />
                </Elements>
              </div>
            </div>
          ) : clientSecret && !stripePromise ? (
            /* Stripe not configured — placeholder for dev without real keys */
            <div className="card shadow-sm">
              <div className="card-header"><strong>Payment (Test Mode — No Stripe Keys)</strong></div>
              <div className="card-body">
                <div className="alert alert-info small">
                  <strong>Stripe is not configured.</strong> Add your Stripe test keys to
                  Rails credentials or environment variables to enable the payment form.
                  <br /><br />
                  <code>STRIPE_SECRET_KEY=sk_test_...</code><br />
                  <code>STRIPE_PUBLISHABLE_KEY=pk_test_...</code>
                </div>
                <p className="text-muted small">
                  Payment Intent created: <code>{clientSecret.substring(0, 30)}…</code>
                </p>
                <button
                  type="button"
                  className="btn btn-outline-secondary w-100"
                  onClick={() => navigate(`/customer/orders/${order.id}`)}
                >
                  Back to Order
                </button>
              </div>
            </div>
          ) : (
            <div className="card shadow-sm">
              <div className="card-body text-center">
                <Loader />
                <p className="text-muted mt-2">Preparing payment…</p>
              </div>
            </div>
          )}

          <p className="text-muted small text-center mt-3">
            Use Stripe test card <strong>4242 4242 4242 4242</strong> with any future date and CVC.
          </p>
        </div>
      </div>
    </main>
  )
}
