import { describe, it, expect } from 'vitest'
import { validateAddressForm, isAddressFormValid } from '../utils/addressValidators'

const VALID = {
  full_name: 'Rahul Sharma',
  phone: '9876543210',
  address_line_1: '123 MG Road',
  address_line_2: '',
  city: 'Mumbai',
  state: 'Maharashtra',
  postal_code: '400001',
  country: 'IN',
}

describe('validateAddressForm', () => {
  it('returns no errors for valid data', () => {
    expect(validateAddressForm(VALID)).toEqual({})
  })

  describe('full_name', () => {
    it('requires full_name', () => {
      const errors = validateAddressForm({ ...VALID, full_name: '' })
      expect(errors.full_name).toBeTruthy()
    })

    it('rejects full_name longer than 100 characters', () => {
      const errors = validateAddressForm({ ...VALID, full_name: 'A'.repeat(101) })
      expect(errors.full_name).toBeTruthy()
    })

    it('accepts full_name exactly 100 characters', () => {
      const errors = validateAddressForm({ ...VALID, full_name: 'A'.repeat(100) })
      expect(errors.full_name).toBeUndefined()
    })
  })

  describe('phone', () => {
    it('requires phone', () => {
      const errors = validateAddressForm({ ...VALID, phone: '' })
      expect(errors.phone).toBeTruthy()
    })

    it('accepts a valid 10-digit mobile number', () => {
      const errors = validateAddressForm({ ...VALID, phone: '9876543210' })
      expect(errors.phone).toBeUndefined()
    })

    it('accepts +91 prefix', () => {
      const errors = validateAddressForm({ ...VALID, phone: '+919876543210' })
      expect(errors.phone).toBeUndefined()
    })

    it('rejects numbers starting with 0', () => {
      const errors = validateAddressForm({ ...VALID, phone: '0876543210' })
      expect(errors.phone).toBeTruthy()
    })

    it('rejects short numbers', () => {
      const errors = validateAddressForm({ ...VALID, phone: '98765' })
      expect(errors.phone).toBeTruthy()
    })

    it('rejects letters', () => {
      const errors = validateAddressForm({ ...VALID, phone: '98765ABCDE' })
      expect(errors.phone).toBeTruthy()
    })
  })

  describe('postal_code', () => {
    it('requires postal_code', () => {
      const errors = validateAddressForm({ ...VALID, postal_code: '' })
      expect(errors.postal_code).toBeTruthy()
    })

    it('accepts a 6-digit PIN', () => {
      const errors = validateAddressForm({ ...VALID, postal_code: '400001' })
      expect(errors.postal_code).toBeUndefined()
    })

    it('rejects a 5-digit postal code', () => {
      const errors = validateAddressForm({ ...VALID, postal_code: '40000' })
      expect(errors.postal_code).toBeTruthy()
    })

    it('rejects letters', () => {
      const errors = validateAddressForm({ ...VALID, postal_code: '40000A' })
      expect(errors.postal_code).toBeTruthy()
    })
  })

  describe('country', () => {
    it('requires country', () => {
      const errors = validateAddressForm({ ...VALID, country: '' })
      expect(errors.country).toBeTruthy()
    })

    it('rejects unsupported country codes', () => {
      const errors = validateAddressForm({ ...VALID, country: 'US' })
      expect(errors.country).toBeTruthy()
    })

    it('accepts IN', () => {
      const errors = validateAddressForm({ ...VALID, country: 'IN' })
      expect(errors.country).toBeUndefined()
    })
  })

  describe('required text fields', () => {
    ['address_line_1', 'city', 'state'].forEach(field => {
      it(`requires ${field}`, () => {
        const errors = validateAddressForm({ ...VALID, [field]: '' })
        expect(errors[field]).toBeTruthy()
      })
    })
  })
})

describe('isAddressFormValid', () => {
  it('returns true for valid data', () => {
    expect(isAddressFormValid(VALID)).toBe(true)
  })

  it('returns false when phone is invalid', () => {
    expect(isAddressFormValid({ ...VALID, phone: 'bad' })).toBe(false)
  })
})
