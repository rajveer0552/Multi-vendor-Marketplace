import {
  describe,
  it,
  expect,
} from 'vitest'

import {
  validateStockAdjustment,
  sanitizeStockAdjustment,
  validateStockThreshold,
} from '../utils/inventoryValidators'

const validAdjustment = {
  movement_type: 'stock_in',
  quantity: '20',
  reason: 'New stock',
}

describe('validateStockAdjustment', () => {
  it('accepts valid stock adjustments', () => {
    expect(
      validateStockAdjustment(validAdjustment, 100),
    ).toEqual({})
  })

  it('rejects empty quantities', () => {
    const errors = validateStockAdjustment(
      { ...validAdjustment, quantity: '' },
      100,
    )

    expect(errors.quantity).toBeDefined()
  })

  it('rejects negative quantities', () => {
    const errors = validateStockAdjustment(
      { ...validAdjustment, quantity: '-5' },
      100,
    )

    expect(errors.quantity).toBeDefined()
  })

  it('rejects zero quantities', () => {
    const errors = validateStockAdjustment(
      { ...validAdjustment, quantity: '0' },
      100,
    )

    expect(errors.quantity).toBeDefined()
  })

  it('rejects decimal quantities', () => {
    const errors = validateStockAdjustment(
      { ...validAdjustment, quantity: '2.5' },
      100,
    )

    expect(errors.quantity).toBeDefined()
  })

  it('rejects stock removal exceeding available stock', () => {
    const errors = validateStockAdjustment(
      {
        ...validAdjustment,
        movement_type: 'stock_out',
        quantity: '101',
      },
      100,
    )

    expect(errors.quantity).toBe(
      'Quantity exceeds available stock',
    )
  })

  it('allows removing all available stock', () => {
    const errors = validateStockAdjustment(
      {
        ...validAdjustment,
        movement_type: 'stock_out',
        quantity: '100',
      },
      100,
    )

    expect(errors).toEqual({})
  })

  it('rejects missing reasons', () => {
    const errors = validateStockAdjustment(
      { ...validAdjustment, reason: ' ' },
      100,
    )

    expect(errors.reason).toBeDefined()
  })

  it('rejects invalid movement types', () => {
    const errors = validateStockAdjustment(
      { ...validAdjustment, movement_type: 'invalid' },
      100,
    )

    expect(errors.movement_type).toBeDefined()
  })

  it('rejects excessively long reasons', () => {
    const errors = validateStockAdjustment(
      { ...validAdjustment, reason: 'a'.repeat(501) },
      100,
    )

    expect(errors.reason).toBeDefined()
  })
})

describe('sanitizeStockAdjustment', () => {
  it('converts quantity to a number and trims reason', () => {
    expect(
      sanitizeStockAdjustment({
        movement_type: 'stock_in',
        quantity: '20',
        reason: '  New stock  ',
      }),
    ).toEqual({
      movement_type: 'stock_in',
      quantity: 20,
      reason: 'New stock',
    })
  })
})

describe('validateStockThreshold', () => {
  it('accepts valid thresholds', () => {
    expect(validateStockThreshold('20')).toBe('')
  })

  it('accepts zero', () => {
    expect(validateStockThreshold('0')).toBe('')
  })

  it('rejects negative thresholds', () => {
    expect(validateStockThreshold('-1')).not.toBe('')
  })

  it('rejects decimal thresholds', () => {
    expect(validateStockThreshold('2.5')).not.toBe('')
  })

  it('rejects empty thresholds', () => {
    expect(validateStockThreshold('')).not.toBe('')
  })

  it('rejects quantities exceeding the integer limit', () => {
    expect(
      validateStockThreshold('2147483648'),
    ).not.toBe('')
  })
})