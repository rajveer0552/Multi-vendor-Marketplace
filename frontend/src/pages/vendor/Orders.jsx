import { useState, useEffect } from 'react'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'

import { listVendorOrders, advanceVendorOrder } from '../../api/vendorOrders'
import { formatCurrency } from '../../utils/currency'

const NEXT_STATUS = {
  pending: 'processing',
  processing: 'shipped',
  shipped: 'delivered',
}

const NEXT_LABEL = {
  pending: 'Mark Processing',
  processing: 'Mark Shipped',
  shipped: 'Mark Delivered',
}

export default function VendorOrders() {
  const [vendorOrders, setVendorOrders] = useState([])
  const [loading, setLoading]           = useState(true)
  const [busy, setBusy]                 = useState(false)
  const [error, setError]               = useState('')

  const [trackingMap, setTrackingMap] = useState({})
  const [carrierMap, setCarrierMap]   = useState({})

  useEffect(() => {
    let active = true

    async function load() {
      try {
        const data = await listVendorOrders()
        if (active) setVendorOrders(data)
      } catch (err) {
        if (active) setError(err.message)
      } finally {
        if (active) setLoading(false)
      }
    }

    load()
    return () => { active = false }
  }, [])

  async function handleAdvance(vo) {
    const nextStatus = NEXT_STATUS[vo.fulfilment_status]
    if (!nextStatus) return

    setBusy(true)
    setError('')
    try {
      const updated = await advanceVendorOrder(
        vo.id,
        nextStatus,
        trackingMap[vo.id] || '',
        carrierMap[vo.id] || ''
      )
      setVendorOrders(prev => prev.map(v => v.id === updated.id ? updated : v))
    } catch (err) {
      setError(err.message)
    } finally {
      setBusy(false)
    }
  }

  if (loading) return <div className="container py-4"><Loader /></div>

  return (
    <main className="container py-4">
      <h1 className="h2 mb-4">My Orders</h1>

      {error && <ErrorAlert message={error} />}

      {vendorOrders.length === 0 ? (
        <div className="card shadow-sm text-center py-5">
          <div className="card-body">
            <h2 className="h4">No Orders Yet</h2>
            <p className="text-muted">Orders for your products will appear here.</p>
          </div>
        </div>
      ) : (
        <div className="d-flex flex-column gap-3">
          {vendorOrders.map(vo => (
            <div key={vo.id} className="card shadow-sm">
              <div className="card-body">
                <div className="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                  <div>
                    <p className="mb-0 fw-semibold">{vo.order_number}</p>
                    <p className="mb-0 text-muted small">
                      {new Date(vo.created_at).toLocaleDateString('en-IN')}
                    </p>
                  </div>
                  <div className="d-flex gap-2 align-items-center">
                    <span className={`badge text-bg-${statusColor(vo.fulfilment_status)} text-capitalize`}>
                      {vo.fulfilment_status.replace(/_/g, ' ')}
                    </span>
                    <span className="fw-bold">{formatCurrency(vo.vendor_earnings)}</span>
                  </div>
                </div>

                {/* Items */}
                <ul className="list-unstyled mb-2 small">
                  {vo.items.map(item => (
                    <li key={item.id} className="text-muted">
                      {item.product_name} × {item.quantity} — {formatCurrency(item.line_total)}
                    </li>
                  ))}
                </ul>

                {/* Tracking info for shipping step */}
                {vo.fulfilment_status === 'processing' && (
                  <div className="row g-2 mb-2">
                    <div className="col-sm-6">
                      <input
                        type="text"
                        className="form-control form-control-sm"
                        placeholder="Tracking number (optional)"
                        value={trackingMap[vo.id] || ''}
                        onChange={e => setTrackingMap(p => ({ ...p, [vo.id]: e.target.value }))}
                      />
                    </div>
                    <div className="col-sm-6">
                      <input
                        type="text"
                        className="form-control form-control-sm"
                        placeholder="Carrier (optional)"
                        value={carrierMap[vo.id] || ''}
                        onChange={e => setCarrierMap(p => ({ ...p, [vo.id]: e.target.value }))}
                      />
                    </div>
                  </div>
                )}

                {vo.tracking_number && (
                  <p className="small text-muted mb-1">
                    Tracking: {vo.tracking_number} {vo.carrier && `(${vo.carrier})`}
                  </p>
                )}

                {NEXT_STATUS[vo.fulfilment_status] && (
                  <button
                    type="button"
                    className="btn btn-sm btn-primary"
                    onClick={() => handleAdvance(vo)}
                    disabled={busy}
                  >
                    {NEXT_LABEL[vo.fulfilment_status]}
                  </button>
                )}
              </div>
            </div>
          ))}
        </div>
      )}
    </main>
  )
}

function statusColor(status) {
  const map = {
    pending: 'warning',
    processing: 'primary',
    shipped: 'info',
    delivered: 'success',
    cancelled: 'danger',
  }
  return map[status] || 'secondary'
}
