import {
  beforeEach,
  describe,
  it,
  expect,
  vi,
} from 'vitest'

import { render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router-dom'

import useAuth from '../hooks/useAuth'
import useCart from '../hooks/useCart'

import AddToCartButton from '../components/cart/AddToCartButton'

vi.mock('../hooks/useAuth', () => ({
  default: vi.fn(),
}))

vi.mock('../hooks/useCart', () => ({
  default: vi.fn(),
}))

const addItem = vi.fn()

const product = {
  id: 1,
  name: 'Cotton Shirt',
  availability: 'in_stock',
}

function renderButton(overrides = {}) {
  return render(
    <MemoryRouter>
      <AddToCartButton
        product={{ ...product, ...overrides }}
      />
    </MemoryRouter>,
  )
}

describe('AddToCartButton', () => {
  beforeEach(() => {
    addItem.mockReset()
    addItem.mockResolvedValue({})

    useAuth.mockReturnValue({
      user: { id: 1, role: 'customer' },
      loading: false,
    })

    useCart.mockReturnValue({
      addItem,
      busy: false,
    })
  })

  it('renders the Add to Cart button', () => {
    renderButton()

    expect(
      screen.getByRole('button', { name: 'Add to Cart' }),
    ).toBeInTheDocument()
  })

  it('adds the product to the cart', async () => {
    const user = userEvent.setup()

    renderButton()

    await user.click(
      screen.getByRole('button', { name: 'Add to Cart' }),
    )

    expect(addItem).toHaveBeenCalledWith(1, 1)
  })

  it('displays a success message', async () => {
    const user = userEvent.setup()

    renderButton()

    await user.click(
      screen.getByRole('button', { name: 'Add to Cart' }),
    )

    expect(
      await screen.findByText('Added to cart successfully'),
    ).toBeInTheDocument()
  })

  it('disables out-of-stock products', () => {
    renderButton({ availability: 'out_of_stock' })

    expect(
      screen.getByRole('button', { name: 'Out of Stock' }),
    ).toBeDisabled()
  })

  it('hides the button for vendors', () => {
    useAuth.mockReturnValue({
      user: { id: 2, role: 'vendor' },
      loading: false,
    })

    renderButton()

    expect(
      screen.queryByRole('button', { name: 'Add to Cart' }),
    ).not.toBeInTheDocument()
  })

  it('displays an API error', async () => {
    const user = userEvent.setup()

    addItem.mockRejectedValue(
      new Error('Insufficient available stock'),
    )

    renderButton()

    await user.click(
      screen.getByRole('button', { name: 'Add to Cart' }),
    )

    expect(
      await screen.findByText('Insufficient available stock'),
    ).toBeInTheDocument()
  })
})