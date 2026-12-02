import { validateEmail } from './validators'

export const initialVendorValues = {
  business_name: '',
  store_name: '',
  description: '',
  business_email: '',
  phone_number: '',
  address: '',
  city: '',
  state: '',
  country: '',
  postal_code: '',
}

const requiredFields = {
  business_name: 'Business name',
  store_name: 'Store name',
  description: 'Business description',
  business_email: 'Business email',
  phone_number: 'Phone number',
  address: 'Address',
  city: 'City',
  state: 'State',
  country: 'Country',
  postal_code: 'Postal code',
}

const maximumLengths = {
  business_name: 100,
  store_name: 100,
  description: 2000,
  business_email: 254,
  address: 255,
  city: 100,
  state: 100,
  country: 100,
  postal_code: 20,
}

export function validateVendorApplication(values) {
  const errors = {}

  Object.entries(requiredFields).forEach(([field, label]) => {
    if (!values[field]?.trim()) {
      errors[field] = `${label} is required`
    }
  })

  Object.entries(maximumLengths).forEach(([field, max]) => {
    if (values[field]?.trim().length > max) {
      errors[field] = `Maximum ${max} characters allowed`
    }
  })

  if (
    values.business_email &&
    !validateEmail(values.business_email.trim())
  ) {
    errors.business_email = 'Enter a valid business email'
  }

  if (
    values.phone_number &&
    !/^\+?[0-9][0-9 ()-]{6,19}$/.test(
      values.phone_number.trim(),
    )
  ) {
    errors.phone_number = 'Enter a valid phone number'
  }

  return errors
}

export function sanitizeVendorApplication(values) {
  return Object.fromEntries(
    Object.keys(initialVendorValues).map((key) => [
      key,
      values[key]?.trim() || '',
    ]),
  )
}