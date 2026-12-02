import { describe, it, expect, vi } from 'vitest'

import { apiRequest } from '../api/client'

import {
  getCart,
  addCartItem,
  updateCartItem,
  removeCartItem,
  clearCart,
} from '../api/cart'

vi.mock('../api/client', () => ({
  apiRequest: vi.fn(),
}))

describe('Cart API', () => {
  it('fetches the current cart', async () => {
    await getCart()

    expect(apiRequest).toHaveBeenCalledWith('/cart')
  })

  it('adds a product to the cart', async () => {
    await addCartItem(1, 2)

    expect(apiRequest).toHaveBeenCalledWith('/cart/items', {
      method: 'POST',
      body: JSON.stringify({
        cart_item: {
          product_id: 1,
          quantity: 2,
        },
      }),
    })
  })

  it('uses a default quantity of one', async () => {
    await addCartItem(1)

    expect(apiRequest).toHaveBeenCalledWith('/cart/items', {
      method: 'POST',
      body: JSON.stringify({
        cart_item: {
          product_id: 1,
          quantity: 1,
        },
      }),
    })
  })

  it('updates an existing cart item', async () => {
    await updateCartItem(1, 5)

    expect(apiRequest).toHaveBeenCalledWith('/cart/items/1', {
      method: 'PATCH',
      body: JSON.stringify({
        cart_item: {
          quantity: 5,
        },
      }),
    })
  })

  it('removes a cart item', async () => {
    await removeCartItem(1)

    expect(apiRequest).toHaveBeenCalledWith('/cart/items/1', {
      method: 'DELETE',
    })
  })

  it('clears the cart', async () => {
    await clearCart()

    expect(apiRequest).toHaveBeenCalledWith('/cart/clear', {
      method: 'DELETE',
    })
  })
})