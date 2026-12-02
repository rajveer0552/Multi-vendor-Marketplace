import { apiRequest } from './client'

export function getCart() {
  return apiRequest('/cart')
}

export function addCartItem(productId, quantity = 1) {
  return apiRequest('/cart/items', {
    method: 'POST',
    body: JSON.stringify({
      cart_item: {
        product_id: productId,
        quantity,
      },
    }),
  })
}

export function updateCartItem(itemId, quantity) {
  return apiRequest(`/cart/items/${itemId}`, {
    method: 'PATCH',
    body: JSON.stringify({
      cart_item: {
        quantity,
      },
    }),
  })
}

export function removeCartItem(itemId) {
  return apiRequest(`/cart/items/${itemId}`, {
    method: 'DELETE',
  })
}

export function clearCart() {
  return apiRequest('/cart/clear', {
    method: 'DELETE',
  })
}