import { describe, it, expect } from 'vitest'

import {
  validateCartQuantity,
} from '../utils/cartValidators'

describe('validateCartQuantity', () => {
  it('accepts a valid quantity', () => {
    expect(validateCartQuantity(5, 10)).toBe('')
  })

  it('accepts a quantity equal to available stock', () => {
    expect(validateCartQuantity(10, 10)).toBe('')
  })

  it('rejects zero quantity', () => {
    expect(validateCartQuantity(0)).not.toBe('')
  })

  it('rejects negative quantities', () => {
    expect(validateCartQuantity(-1)).not.toBe('')
  })

  it('rejects decimal quantities', () => {
    expect(validateCartQuantity(1.5)).not.toBe('')
  })

  it('rejects empty quantities', () => {
    expect(validateCartQuantity('')).not.toBe('')
  })

  it('rejects non-numeric quantities', () => {
    expect(validateCartQuantity('abc')).not.toBe('')
  })

  it('rejects quantities above the maximum limit', () => {
    expect(validateCartQuantity(1000)).not.toBe('')
  })

  it('rejects insufficient available stock', () => {
    expect(validateCartQuantity(11, 10))
      .toBe('Only 10 units are available')
  })
})