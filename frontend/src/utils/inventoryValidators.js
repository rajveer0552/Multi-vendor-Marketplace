export const MAX_STOCK_QUANTITY = 2147483647

export const STOCK_MOVEMENT_TYPES = [
  'stock_in',
  'stock_out',
]

export const INITIAL_ADJUSTMENT_VALUES = {
  movement_type: 'stock_in',
  quantity: '',
  reason: '',
}

export function validateStockAdjustment(
  values,
  availableQuantity,
) {
  const errors = {}

  const quantity = Number(values.quantity)
  const reason = values.reason.trim()

  if (!STOCK_MOVEMENT_TYPES.includes(values.movement_type)) {
    errors.movement_type = 'Select a valid movement type'
  }

  if (
    !/^[1-9]\d*$/.test(String(values.quantity)) ||
    !Number.isSafeInteger(quantity) ||
    quantity > MAX_STOCK_QUANTITY
  ) {
    errors.quantity = 'Enter a valid positive whole number'
  } else if (
    values.movement_type === 'stock_out' &&
    quantity > availableQuantity
  ) {
    errors.quantity = 'Quantity exceeds available stock'
  }

  if (!reason) {
    errors.reason = 'Reason is required'
  } else if (reason.length > 500) {
    errors.reason = 'Reason cannot exceed 500 characters'
  }

  return errors
}

export function sanitizeStockAdjustment(values) {
  return {
    movement_type: values.movement_type,
    quantity: Number(values.quantity),
    reason: values.reason.trim(),
  }
}

export function validateStockThreshold(value) {
  const threshold = Number(value)

  if (
    !/^\d+$/.test(String(value)) ||
    !Number.isSafeInteger(threshold) ||
    threshold > MAX_STOCK_QUANTITY
  ) {
    return 'Enter a valid non-negative whole number'
  }

  return ''
}