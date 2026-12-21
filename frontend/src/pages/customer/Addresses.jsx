import { useState, useEffect, useCallback } from 'react'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import AddressCard from '../../components/addresses/AddressCard'
import AddressForm from '../../components/addresses/AddressForm'

import {
  listAddresses,
  createAddress,
  updateAddress,
  deleteAddress,
  setDefaultShipping,
  setDefaultBilling,
} from '../../api/addresses'

import '../../styles/addresses.css'

export default function Addresses() {
  const [addresses, setAddresses] = useState([])
  const [loading, setLoading]     = useState(true)
  const [busy, setBusy]           = useState(false)
  const [error, setError]         = useState('')
  const [formError, setFormError] = useState('')

  // 'idle' | 'add' | 'edit'
  const [mode, setMode]             = useState('idle')
  const [editTarget, setEditTarget] = useState(null)

  // Initial load
  useEffect(() => {
    let active = true

    async function load() {
      setLoading(true)
      setError('')
      try {
        const data = await listAddresses()
        if (active) setAddresses(data)
      } catch (err) {
        if (active) setError(err.message)
      } finally {
        if (active) setLoading(false)
      }
    }

    load()

    return () => {
      active = false
    }
  }, [])

  // Reload after mutations that change defaults
  const fetchAddresses = useCallback(async () => {
    setLoading(true)
    setError('')
    try {
      const data = await listAddresses()
      setAddresses(data)
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }, [])

  async function handleCreate(values) {
    setBusy(true)
    setFormError('')
    try {
      const created = await createAddress(values)
      setAddresses(prev => [...prev, created])
      setMode('idle')
    } catch (err) {
      setFormError(err.message)
    } finally {
      setBusy(false)
    }
  }

  async function handleUpdate(values) {
    setBusy(true)
    setFormError('')
    try {
      const updated = await updateAddress(editTarget.id, values)
      setAddresses(prev => prev.map(a => (a.id === updated.id ? updated : a)))
      setMode('idle')
      setEditTarget(null)
    } catch (err) {
      setFormError(err.message)
    } finally {
      setBusy(false)
    }
  }

  async function handleDelete(id) {
    setBusy(true)
    setError('')
    try {
      await deleteAddress(id)
      await fetchAddresses()
    } catch (err) {
      setError(err.message)
    } finally {
      setBusy(false)
    }
  }

  async function handleSetDefaultShipping(id) {
    setBusy(true)
    setError('')
    try {
      const updated = await setDefaultShipping(id)
      setAddresses(prev =>
        prev.map(a =>
          a.id === updated.id
            ? updated
            : { ...a, default_shipping: false },
        ),
      )
    } catch (err) {
      setError(err.message)
    } finally {
      setBusy(false)
    }
  }

  async function handleSetDefaultBilling(id) {
    setBusy(true)
    setError('')
    try {
      const updated = await setDefaultBilling(id)
      setAddresses(prev =>
        prev.map(a =>
          a.id === updated.id
            ? updated
            : { ...a, default_billing: false },
        ),
      )
    } catch (err) {
      setError(err.message)
    } finally {
      setBusy(false)
    }
  }

  function openEdit(address) {
    setEditTarget(address)
    setMode('edit')
    setFormError('')
  }

  function closeForm() {
    setMode('idle')
    setEditTarget(null)
    setFormError('')
  }

  if (loading) {
    return (
      <div className="container py-4">
        <Loader />
      </div>
    )
  }

  return (
    <main className="container py-4">
      <div className="d-flex flex-wrap justify-content-between align-items-center mb-4">
        <div>
          <h1 className="h2">My Addresses</h1>
          <p className="text-muted">Manage your saved delivery and billing addresses.</p>
        </div>

        {mode === 'idle' && (
          <button
            type="button"
            className="btn btn-primary"
            onClick={() => { setMode('add'); setFormError('') }}
            disabled={busy}
          >
            + Add Address
          </button>
        )}
      </div>

      {error && <ErrorAlert message={error} />}

      {/* Add form */}
      {mode === 'add' && (
        <div className="card shadow-sm mb-4" data-testid="address-add-form">
          <div className="card-header">
            <strong>New Address</strong>
          </div>
          <div className="card-body">
            {formError && <ErrorAlert message={formError} />}
            <AddressForm
              onSubmit={handleCreate}
              onCancel={closeForm}
              busy={busy}
              submitLabel="Add Address"
            />
          </div>
        </div>
      )}

      {/* Edit form */}
      {mode === 'edit' && editTarget && (
        <div className="card shadow-sm mb-4" data-testid="address-edit-form">
          <div className="card-header">
            <strong>Edit Address</strong>
          </div>
          <div className="card-body">
            {formError && <ErrorAlert message={formError} />}
            <AddressForm
              key={editTarget.id}
              initialValues={editTarget}
              onSubmit={handleUpdate}
              onCancel={closeForm}
              busy={busy}
              submitLabel="Update Address"
            />
          </div>
        </div>
      )}

      {/* Address list */}
      {addresses.length === 0 && mode === 'idle' ? (
        <div className="card shadow-sm text-center py-5">
          <div className="card-body">
            <h2 className="h4">No Saved Addresses</h2>
            <p className="text-muted">
              Add an address to use during checkout.
            </p>
            <button
              type="button"
              className="btn btn-primary"
              onClick={() => setMode('add')}
            >
              Add Your First Address
            </button>
          </div>
        </div>
      ) : (
        <div className="row g-3">
          {addresses.map(address => (
            <div key={address.id} className="col-md-6 col-lg-4">
              <AddressCard
                address={address}
                onEdit={openEdit}
                onDelete={handleDelete}
                onSetDefaultShipping={handleSetDefaultShipping}
                onSetDefaultBilling={handleSetDefaultBilling}
                busy={busy}
              />
            </div>
          ))}
        </div>
      )}
    </main>
  )
}
