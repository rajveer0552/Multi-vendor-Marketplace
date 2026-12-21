import { useState } from 'react'
import {
  PaymentElement,
  useStripe,
  useElements,
} from '@stripe/react-stripe-js'

export default function StripePaymentForm({ onSuccess, onError, amount }) {
  const stripe   = useStripe()
  const elements = useElements()
  const [processing, setProcessing] = useState(false)
  const [message, setMessage]       = useState('')

  async function handleSubmit(e) {
    e.preventDefault()

    if (!stripe || !elements) return

    setProcessing(true)
    setMessage('')

    const { error, paymentIntent } = await stripe.confirmPayment({
      elements,
      confirmParams: {
        // After 3D-Secure redirect, return here
        return_url: `${window.location.origin}/customer/orders`,
      },
      redirect: 'if_required',
    })

    if (error) {
      setMessage(error.message)
      onError?.(error.message)
    } else if (paymentIntent?.status === 'succeeded') {
      onSuccess?.(paymentIntent)
    } else {
      setMessage('Payment is processing. Check your orders for confirmation.')
    }

    setProcessing(false)
  }

  return (
    <form onSubmit={handleSubmit}>
      <PaymentElement
        options={{
          layout: 'tabs',
        }}
      />

      {message && (
        <div className="alert alert-danger mt-3 py-2 small">{message}</div>
      )}

      <button
        type="submit"
        className="btn btn-success w-100 mt-3"
        disabled={!stripe || processing}
      >
        {processing ? 'Processing…' : `Pay ₹${Number(amount).toLocaleString('en-IN')}`}
      </button>

      <p className="text-muted small text-center mt-2">
        🔒 Secured by Stripe — test mode
      </p>
    </form>
  )
}
