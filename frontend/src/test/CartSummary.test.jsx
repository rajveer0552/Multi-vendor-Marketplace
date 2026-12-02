import { describe, it, expect } from 'vitest'

import { render, screen } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'

import CartSummary from '../components/cart/CartSummary'

const cart = {
  currency: 'INR',
  item_count: 2,
  total_quantity: 5,
  subtotal: '2499.95',
  checkout_eligible: true,
}

function renderSummary(overrides = {}) {
  render(
    <MemoryRouter>
      <CartSummary cart={{ ...cart, ...overrides }} />
    </MemoryRouter>,
  )
}

describe('CartSummary', () => {
  it('displays the order summary', () => {
    renderSummary()

    expect(
      screen.getByText('Order Summary'),
    ).toBeInTheDocument()
  })

  it('displays the subtotal and total', () => {
    renderSummary()

    expect(
      screen.getAllByText(/2,499\.95/),
    ).toHaveLength(2)
  })

  it('displays a warning for unavailable products', () => {
    renderSummary({ checkout_eligible: false })

    expect(
      screen.getByText(
        'Please resolve unavailable products before checkout.',
      ),
    ).toBeInTheDocument()
  })

  it('links back to the product catalogue', () => {
    renderSummary()

    expect(
      screen.getByRole('link', {
        name: 'Continue Shopping',
      }),
    ).toHaveAttribute('href', '/products')
  })
})