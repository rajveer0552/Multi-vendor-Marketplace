import { useState } from 'react'
import ErrorAlert from './ErrorAlert'

import {
  initialVendorValues,
  sanitizeVendorApplication,
  validateVendorApplication,
} from '../../utils/vendorValidators'

const fields = [
  {
    name: 'business_name',
    label: 'Business Name',
    type: 'text',
  },
  {
    name: 'store_name',
    label: 'Store Name',
    type: 'text',
  },
  {
    name: 'business_email',
    label: 'Business Email',
    type: 'email',
  },
  {
    name: 'phone_number',
    label: 'Phone Number',
    type: 'tel',
  },
  {
    name: 'address',
    label: 'Business Address',
    type: 'text',
    fullWidth: true,
  },
  {
    name: 'city',
    label: 'City',
    type: 'text',
  },
  {
    name: 'state',
    label: 'State',
    type: 'text',
  },
  {
    name: 'country',
    label: 'Country',
    type: 'text',
  },
  {
    name: 'postal_code',
    label: 'Postal Code',
    type: 'text',
  },
]

export default function VendorApplicationForm({
  profile,
  onSubmit,
}) {
  const [values, setValues] = useState(() => ({
    ...initialVendorValues,
    ...(profile
      ? sanitizeVendorApplication(profile)
      : {}),
  }))

  const [errors, setErrors] = useState({})
  const [serverError, setServerError] = useState('')
  const [submitting, setSubmitting] = useState(false)

  function handleChange(event) {
    const { name, value } = event.target

    setValues((previous) => ({
      ...previous,
      [name]: value,
    }))

    setErrors((previous) => ({
      ...previous,
      [name]: '',
    }))
  }

  async function handleSubmit(event) {
    event.preventDefault()
    setServerError('')

    const validationErrors =
      validateVendorApplication(values)

    setErrors(validationErrors)

    if (Object.keys(validationErrors).length > 0) {
      return
    }

    setSubmitting(true)

    try {
      await onSubmit(
        sanitizeVendorApplication(values),
      )
    } catch (error) {
      setServerError(error.message)
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <div className="card shadow-sm">
      <div className="card-body p-4 p-md-5">
        <h4 className="mb-4">
          {profile
            ? 'Update and Resubmit Application'
            : 'Business Registration Details'}
        </h4>

        <ErrorAlert message={serverError} />

        <form onSubmit={handleSubmit} noValidate>
          <div className="row g-3">
            {fields.map((field) => (
              <div
                key={field.name}
                className={
                  field.fullWidth
                    ? 'col-12'
                    : 'col-md-6'
                }
              >
                <label
                  htmlFor={field.name}
                  className="form-label"
                >
                  {field.label}
                </label>

                <input
                  id={field.name}
                  name={field.name}
                  type={field.type}
                  value={values[field.name]}
                  onChange={handleChange}
                  disabled={submitting}
                  required
                  className={`form-control ${
                    errors[field.name]
                      ? 'is-invalid'
                      : ''
                  }`}
                />

                <div className="invalid-feedback">
                  {errors[field.name]}
                </div>
              </div>
            ))}

            <div className="col-12">
              <label
                htmlFor="description"
                className="form-label"
              >
                Business Description
              </label>

              <textarea
                id="description"
                name="description"
                rows={5}
                value={values.description}
                onChange={handleChange}
                disabled={submitting}
                required
                maxLength={2000}
                className={`form-control ${
                  errors.description
                    ? 'is-invalid'
                    : ''
                }`}
              />

              <div className="invalid-feedback">
                {errors.description}
              </div>

              <div className="form-text text-end">
                {values.description.length}/2000
              </div>
            </div>
          </div>

          <div className="alert alert-light border mt-4">
            Your application will be reviewed by an
            administrator before you can start selling.
          </div>

          <button
            type="submit"
            className="btn btn-primary"
            disabled={submitting}
          >
            {submitting
              ? 'Submitting...'
              : profile
                ? 'Resubmit Application'
                : 'Submit Application'}
          </button>
        </form>
      </div>
    </div>
  )
}