import { describe, expect, it } from 'vitest'

import {
  initialVendorValues,
  validateVendorApplication,
  sanitizeVendorApplication,
} from '../utils/vendorValidators'

const validValues = {
  business_name: 'Fresh Basket Enterprises',
  store_name: 'Fresh Basket',
  description: 'A grocery and essentials store.',
  business_email: 'business@example.com',
  phone_number: '+919876543210',
  address: '123 Market Road',
  city: 'Indore',
  state: 'Madhya Pradesh',
  country: 'India',
  postal_code: '452001',
}

describe('validateVendorApplication', () => {
  it('accepts valid application details', () => {
    expect(
      validateVendorApplication(validValues),
    ).toEqual({})
  })

  it('requires all business details', () => {
    expect(
      Object.keys(
        validateVendorApplication(initialVendorValues),
      ),
    ).toHaveLength(10)
  })

  it('requires a store name', () => {
    const errors = validateVendorApplication({
      ...validValues,
      store_name: '',
    })

    expect(errors.store_name).toBe(
      'Store name is required',
    )
  })

  it('rejects invalid email addresses', () => {
    const errors = validateVendorApplication({
      ...validValues,
      business_email: 'invalid-email',
    })

    expect(errors.business_email).toBe(
      'Enter a valid business email',
    )
  })

  it('rejects invalid phone numbers', () => {
    const errors = validateVendorApplication({
      ...validValues,
      phone_number: 'abc',
    })

    expect(errors.phone_number).toBe(
      'Enter a valid phone number',
    )
  })

  it('rejects excessively long store names', () => {
    const errors = validateVendorApplication({
      ...validValues,
      store_name: 'A'.repeat(101),
    })

    expect(errors.store_name).toBe(
      'Maximum 100 characters allowed',
    )
  })

  it('rejects excessively long descriptions', () => {
    const errors = validateVendorApplication({
      ...validValues,
      description: 'A'.repeat(2001),
    })

    expect(errors.description).toBe(
      'Maximum 2000 characters allowed',
    )
  })
})

describe('sanitizeVendorApplication', () => {
  it('trims business details', () => {
    const result = sanitizeVendorApplication({
      ...validValues,
      store_name: ' Fresh Basket ',
    })

    expect(result.store_name).toBe('Fresh Basket')
  })

  it('removes unauthorized attributes', () => {
    const result = sanitizeVendorApplication({
      ...validValues,
      status: 'approved',
      user_id: 100,
    })

    expect(result).not.toHaveProperty('status')
    expect(result).not.toHaveProperty('user_id')
  })
})