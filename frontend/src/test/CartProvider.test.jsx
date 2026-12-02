import {
  beforeEach,
  describe,
  it,
  expect,
  vi,
} from 'vitest'

import {
  render,
  screen,
  waitFor,
} from '@testing-library/react'

import userEvent from '@testing-library/user-event'

import CartProvider from '../context/CartProvider'
import useCart from '../hooks/useCart'
import useAuth from '../hooks/useAuth'

import {
  getCart,
  addCartItem,
  clearCart,
} from '../api/cart'

vi.mock('../hooks/useAuth', () => ({
  default: vi.fn(),
}))

vi.mock('../api/cart', () => ({
  getCart: vi.fn(),
  addCartItem: vi.fn(),
  updateCartItem: vi.fn(),
  removeCartItem: vi.fn(),
  clearCart: vi.fn(),
}))

const emptyCart = {
  id: 1,
  total_quantity: 0,
  items: [],
  subtotal: '0.0',
}

function CartConsumer() {
  const {
    itemCount,
    addItem,
    clearItems,
  } = useCart()

  return (
    <>
      <span>Cart count: {itemCount}</span>

      <button
        type="button"
        onClick={() => addItem(1)}
      >
        Add Product
      </button>

      <button
        type="button"
        onClick={clearItems}
      >
        Clear Products
      </button>
    </>
  )
}

function renderProvider() {
  return render(
    <CartProvider>
      <CartConsumer />
    </CartProvider>,
  )
}

describe('CartProvider', () => {
  beforeEach(() => {
    useAuth.mockReturnValue({
      user: { id: 1, role: 'customer' },
    })

    getCart.mockResolvedValue({
      cart: emptyCart,
    })
  })

  it('loads the customer cart', async () => {
    renderProvider()

    await waitFor(() => {
      expect(getCart).toHaveBeenCalled()
    })
  })

  it('does not load a guest cart', () => {
    useAuth.mockReturnValue({ user: null })

    renderProvider()

    expect(getCart).not.toHaveBeenCalled()
  })

  it('updates the global cart count', async () => {
    const user = userEvent.setup()

    addCartItem.mockResolvedValue({
      cart: {
        ...emptyCart,
        total_quantity: 1,
      },
    })

    renderProvider()

    await user.click(
      screen.getByRole('button', { name: 'Add Product' }),
    )

    expect(
      await screen.findByText('Cart count: 1'),
    ).toBeInTheDocument()
  })

  it('resets the count after clearing the cart', async () => {
    const user = userEvent.setup()

    getCart.mockResolvedValue({
      cart: {
        ...emptyCart,
        total_quantity: 3,
      },
    })

    clearCart.mockResolvedValue({
      cart: emptyCart,
    })

    renderProvider()

    await screen.findByText('Cart count: 3')

    await user.click(
      screen.getByRole('button', { name: 'Clear Products' }),
    )

    expect(
      await screen.findByText('Cart count: 0'),
    ).toBeInTheDocument()
  })
})