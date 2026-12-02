export const MAX_CART_QUANTITY = 999

export function validateCartQuantity(
  value,
  availableQuantity = MAX_CART_QUANTITY,
) {
  const quantity = String(value)

  if (!/^[1-9]\d{0,2}$/.test(quantity)) {
    return 'Quantity must be an integer between 1 and 999'
  }

  if (Number(quantity) > availableQuantity) {
    return `Only ${availableQuantity} units are available`
  }

  return ''
}