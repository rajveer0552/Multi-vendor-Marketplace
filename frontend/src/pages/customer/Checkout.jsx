import { useState, useEffect } from 'react'
import { useNavigate } from 'react-router-dom'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'

import { listAddresses } from '../../api/addresses'
import { checkoutPreview, placeOrder } from '../../api/orders'
import { formatCurrency } from '../../utils/currency'

import '../../styles/checkout.css'

export default function Checkout() {
  const navigate = useNavigate()

  const [addresses, setAddresses]         = useState([])
  const [shippingId, setShippingId]       = useState('')
  const [billingId, setBillingId]         = useState('')
  const [preview, setPreview]             = useState(null)
  const [loadingAddresses, setLoadingAddresses] = useState(true)
  const [loadingPreview, setLoadingPreview]     = useState(false)
  const [placing, setPlacing]             = useState(false)
  const [error, setError]                 = useState('')
  const [previewErrors, setPreviewErrors] = useState([])

  // Load addresses
  useEffect(() => {
    let active = true

    async function load() {
      try {
        const data = await listAddresses()
        if (!active) return
        setAddresses(data)
        const defShip = data.find(a => a.default_shipping)
        const defBill = data.find(a => a.default_billing)
        if (defShip) setShippingId(String(defShip.id))
        if (defBill) setBillingId(String(defBill.id))
      } catch (err) {
        if (active) setError(err.message)
      } finally {
        if (active) setLoadingAddresses(false)
      }
    }

    load()
    return () => { active = false }
  }, [])


  useEffect(() => {
    if (!shippingId || !billingId) return

    let active = true

    async function runPreview() {
      setLoadingPreview(true)
      setPreviewErrors([])
      setPreview(null)
      try {
        const data = await checkoutPreview(shippingId, billingId)
        if (active) setPreview(data)
      } catch (err) {
        if (active) setPreviewErrors(err.errors?.length ? err.errors : [err.message])
      } finally {
        if (active) setLoadingPreview(false)
      }
    }

    runPreview()
    return () => { active = false }
  }, [shippingId, billingId])

  async function handlePlaceOrder() {
    setPlacing(true)
    setError('')
    try {
      const idempotencyKey = `checkout-${Date.now()}`
      const order = await placeOrder(shippingId, billingId, idempotencyKey)
      navigate(`/customer/orders/${order.id}`)
    } catch (err) {
      setError(err.message)
    } finally {
      setPlacing(false)
    }
  }

  if (loadingAddresses) return <div className="container py-4"><Loader /></div>

  return (
    <main className="container py-4">
      <h1 className="h2 mb-4">Checkout</h1>

      {error && <ErrorAlert message={error} />}

      <div className="row g-4">
        {/* Address selection */}
        <div className="col-lg-7">
          <div className="card shadow-sm mb-3">
            <div className="card-header"><strong>Shipping Address</strong></div>
            <div className="card-body">
              {addresses.length === 0 ? (
                <p className="text-muted">No addresses saved. <a href="/customer/addresses">Add one</a>.</p>
              ) : (
                <select
                  className="form-select"
                  value={shippingId}
                  onChange={e => setShippingId(e.target.value)}
                >
                  <option value="">Select shipping address</option>
                  {addresses.map(a => (
                    <option key={a.id} value={a.id}>
                      {a.full_name} — {a.address_line_1}, {a.city} {a.postal_code}
                    </option>
                  ))}
                </select>
              )}
            </div>
          </div>

          <div className="card shadow-sm mb-3">
            <div className="card-header"><strong>Billing Address</strong></div>
            <div className="card-body">
              {addresses.length === 0 ? (
                <p className="text-muted">No addresses saved.</p>
              ) : (
                <select
                  className="form-select"
                  value={billingId}
                  onChange={e => setBillingId(e.target.value)}
                >
                  <option value="">Select billing address</option>
                  {addresses.map(a => (
                    <option key={a.id} value={a.id}>
                      {a.full_name} — {a.address_line_1}, {a.city} {a.postal_code}
                    </option>
                  ))}
                </select>
              )}
            </div>
          </div>
        </div>

        {/* Order summary */}
        <div className="col-lg-5">
          <div className="card shadow-sm">
            <div className="card-header"><strong>Order Summary</strong></div>
            <div className="card-body">
              {loadingPreview && <Loader />}

              {previewErrors.length > 0 && (
                <div className="alert alert-danger py-2">
                  <ul className="mb-0 ps-3">
                    {previewErrors.map((e, i) => <li key={i}>{e}</li>)}
                  </ul>
                </div>
              )}

              {preview && (
                <>
                  {preview.line_items.map((item, i) => (
                    <div key={i} className="d-flex justify-content-between mb-2 small">
                      <span>{item.product_name} × {item.quantity}</span>
                      <span>{formatCurrency(item.line_total)}</span>
                    </div>
                  ))}
                  <hr />
                  <div className="d-flex justify-content-between mb-1">
                    <span>Subtotal</span>
                    <span>{formatCurrency(preview.subtotal)}</span>
                  </div>
                  <div className="d-flex justify-content-between mb-1 text-muted small">
                    <span>Shipping</span>
                    <span>{formatCurrency(preview.shipping_amount)}</span>
                  </div>
                  <div className="d-flex justify-content-between mb-1 text-muted small">
                    <span>GST (18%)</span>
                    <span>{formatCurrency(preview.tax_amount)}</span>
                  </div>
                  <hr />
                  <div className="d-flex justify-content-between fw-bold">
                    <span>Total</span>
                    <span>{formatCurrency(preview.total_amount)}</span>
                  </div>

                  <button
                    type="button"
                    className="btn btn-primary w-100 mt-3"
                    onClick={handlePlaceOrder}
                    disabled={placing}
                  >
                    {placing ? 'Placing Order…' : 'Place Order'}
                  </button>

                  <p className="text-muted small mt-2 text-center">
                    Payment will be completed in the next step.
                  </p>
                </>
              )}

              {!preview && !loadingPreview && previewErrors.length === 0 && (
                <p className="text-muted">Select addresses to see order summary.</p>
              )}
            </div>
          </div>
        </div>
      </div>
    </main>
  )
}
