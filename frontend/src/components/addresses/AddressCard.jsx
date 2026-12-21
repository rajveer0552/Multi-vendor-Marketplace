import { useState } from 'react'

export default function AddressCard({
  address,
  onEdit,
  onDelete,
  onSetDefaultShipping,
  onSetDefaultBilling,
  busy,
}) {
  const [confirmDelete, setConfirmDelete] = useState(false)

  return (
    <div className="card shadow-sm mb-3" data-testid="address-card">
      <div className="card-body">
        {/* Default badges */}
        <div className="mb-2 d-flex flex-wrap gap-2">
          {address.default_shipping && (
            <span className="badge text-bg-primary">
              Default Shipping
            </span>
          )}
          {address.default_billing && (
            <span className="badge text-bg-success">
              Default Billing
            </span>
          )}
        </div>

        {/* Address details */}
        <p className="fw-semibold mb-1">{address.full_name}</p>
        <p className="mb-1 text-muted">{address.phone}</p>
        <p className="mb-1">{address.address_line_1}</p>
        {address.address_line_2 && (
          <p className="mb-1">{address.address_line_2}</p>
        )}
        <p className="mb-0">
          {address.city}, {address.state} – {address.postal_code}
        </p>
        <p className="mb-0 text-muted">{address.country}</p>

        {/* Actions */}
        {!confirmDelete ? (
          <div className="mt-3 d-flex flex-wrap gap-2">
            <button
              type="button"
              className="btn btn-sm btn-outline-secondary"
              onClick={() => onEdit(address)}
              disabled={busy}
            >
              Edit
            </button>

            <button
              type="button"
              className="btn btn-sm btn-outline-danger"
              onClick={() => setConfirmDelete(true)}
              disabled={busy}
            >
              Delete
            </button>

            {!address.default_shipping && (
              <button
                type="button"
                className="btn btn-sm btn-outline-primary"
                onClick={() => onSetDefaultShipping(address.id)}
                disabled={busy}
              >
                Set Default Shipping
              </button>
            )}

            {!address.default_billing && (
              <button
                type="button"
                className="btn btn-sm btn-outline-success"
                onClick={() => onSetDefaultBilling(address.id)}
                disabled={busy}
              >
                Set Default Billing
              </button>
            )}
          </div>
        ) : (
          <div className="mt-3 alert alert-warning py-2">
            <p className="mb-2 small">Delete this address?</p>
            <div className="d-flex gap-2">
              <button
                type="button"
                className="btn btn-sm btn-danger"
                onClick={() => {
                  setConfirmDelete(false)
                  onDelete(address.id)
                }}
                disabled={busy}
              >
                Yes, Delete
              </button>
              <button
                type="button"
                className="btn btn-sm btn-outline-secondary"
                onClick={() => setConfirmDelete(false)}
                disabled={busy}
              >
                Cancel
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}
