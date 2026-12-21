import { useState } from 'react'
import { validateAddressForm } from '../../utils/addressValidators'

const EMPTY_FORM = {
  full_name: '',
  phone: '',
  address_line_1: '',
  address_line_2: '',
  city: '',
  state: '',
  postal_code: '',
  country: 'IN',
}

export default function AddressForm({
  initialValues,
  onSubmit,
  onCancel,
  busy,
  submitLabel = 'Save Address',
}) {
  const [values, setValues]   = useState(initialValues || EMPTY_FORM)
  const [errors, setErrors]   = useState({})
  const [touched, setTouched] = useState({})

  function handleChange(e) {
    const { name, value } = e.target
    setValues(prev => ({ ...prev, [name]: value }))
  }

  function handleBlur(e) {
    const { name } = e.target
    setTouched(prev => ({ ...prev, [name]: true }))
    const fieldErrors = validateAddressForm({ ...values, [name]: values[name] })
    setErrors(prev => ({ ...prev, [name]: fieldErrors[name] }))
  }

  async function handleSubmit(e) {
    e.preventDefault()

    const allErrors = validateAddressForm(values)
    // Mark all fields touched
    const allTouched = Object.keys(EMPTY_FORM).reduce(
      (acc, k) => ({ ...acc, [k]: true }),
      {},
    )
    setTouched(allTouched)
    setErrors(allErrors)

    if (Object.keys(allErrors).length > 0) return

    await onSubmit(values)
  }

  function fieldError(name) {
    return touched[name] && errors[name]
  }

  function inputClass(name) {
    return `form-control${fieldError(name) ? ' is-invalid' : ''}`
  }

  return (
    <form onSubmit={handleSubmit} noValidate>
      <div className="row g-3">
        {/* Full name */}
        <div className="col-12">
          <label htmlFor="full_name" className="form-label">
            Full Name <span className="text-danger">*</span>
          </label>
          <input
            id="full_name"
            name="full_name"
            type="text"
            className={inputClass('full_name')}
            value={values.full_name}
            onChange={handleChange}
            onBlur={handleBlur}
            maxLength={100}
            disabled={busy}
          />
          {fieldError('full_name') && (
            <div className="invalid-feedback">{errors.full_name}</div>
          )}
        </div>

        {/* Phone */}
        <div className="col-sm-6">
          <label htmlFor="phone" className="form-label">
            Phone <span className="text-danger">*</span>
          </label>
          <input
            id="phone"
            name="phone"
            type="tel"
            className={inputClass('phone')}
            value={values.phone}
            onChange={handleChange}
            onBlur={handleBlur}
            maxLength={15}
            disabled={busy}
            placeholder="9876543210"
          />
          {fieldError('phone') && (
            <div className="invalid-feedback">{errors.phone}</div>
          )}
        </div>

        {/* Country */}
        <div className="col-sm-6">
          <label htmlFor="country" className="form-label">
            Country <span className="text-danger">*</span>
          </label>
          <select
            id="country"
            name="country"
            className={inputClass('country')}
            value={values.country}
            onChange={handleChange}
            onBlur={handleBlur}
            disabled={busy}
          >
            <option value="IN">India (IN)</option>
          </select>
          {fieldError('country') && (
            <div className="invalid-feedback">{errors.country}</div>
          )}
        </div>

        {/* Address line 1 */}
        <div className="col-12">
          <label htmlFor="address_line_1" className="form-label">
            Address Line 1 <span className="text-danger">*</span>
          </label>
          <input
            id="address_line_1"
            name="address_line_1"
            type="text"
            className={inputClass('address_line_1')}
            value={values.address_line_1}
            onChange={handleChange}
            onBlur={handleBlur}
            maxLength={255}
            disabled={busy}
            placeholder="House / flat / building"
          />
          {fieldError('address_line_1') && (
            <div className="invalid-feedback">{errors.address_line_1}</div>
          )}
        </div>

        {/* Address line 2 */}
        <div className="col-12">
          <label htmlFor="address_line_2" className="form-label">
            Address Line 2
            <span className="text-muted ms-1 small">(optional)</span>
          </label>
          <input
            id="address_line_2"
            name="address_line_2"
            type="text"
            className={inputClass('address_line_2')}
            value={values.address_line_2}
            onChange={handleChange}
            onBlur={handleBlur}
            maxLength={255}
            disabled={busy}
            placeholder="Area / locality / landmark"
          />
          {fieldError('address_line_2') && (
            <div className="invalid-feedback">{errors.address_line_2}</div>
          )}
        </div>

        {/* City */}
        <div className="col-sm-6">
          <label htmlFor="city" className="form-label">
            City <span className="text-danger">*</span>
          </label>
          <input
            id="city"
            name="city"
            type="text"
            className={inputClass('city')}
            value={values.city}
            onChange={handleChange}
            onBlur={handleBlur}
            maxLength={100}
            disabled={busy}
          />
          {fieldError('city') && (
            <div className="invalid-feedback">{errors.city}</div>
          )}
        </div>

        {/* State */}
        <div className="col-sm-6">
          <label htmlFor="state" className="form-label">
            State <span className="text-danger">*</span>
          </label>
          <input
            id="state"
            name="state"
            type="text"
            className={inputClass('state')}
            value={values.state}
            onChange={handleChange}
            onBlur={handleBlur}
            maxLength={100}
            disabled={busy}
          />
          {fieldError('state') && (
            <div className="invalid-feedback">{errors.state}</div>
          )}
        </div>

        {/* Postal code */}
        <div className="col-sm-4">
          <label htmlFor="postal_code" className="form-label">
            PIN Code <span className="text-danger">*</span>
          </label>
          <input
            id="postal_code"
            name="postal_code"
            type="text"
            className={inputClass('postal_code')}
            value={values.postal_code}
            onChange={handleChange}
            onBlur={handleBlur}
            maxLength={6}
            disabled={busy}
            placeholder="400001"
          />
          {fieldError('postal_code') && (
            <div className="invalid-feedback">{errors.postal_code}</div>
          )}
        </div>
      </div>

      {/* Buttons */}
      <div className="mt-4 d-flex gap-2">
        <button
          type="submit"
          className="btn btn-primary"
          disabled={busy}
        >
          {busy ? 'Saving…' : submitLabel}
        </button>

        {onCancel && (
          <button
            type="button"
            className="btn btn-outline-secondary"
            onClick={onCancel}
            disabled={busy}
          >
            Cancel
          </button>
        )}
      </div>
    </form>
  )
}
