import {
  describe,
  it,
  expect,
} from 'vitest'

import {
  render,
  screen,
} from '@testing-library/react'

import StockStatusBadge from '../components/inventory/StockStatusBadge'

describe('StockStatusBadge', () => {
  it('displays in-stock status', () => {
    render(
      <StockStatusBadge status="in_stock" />,
    )

    expect(
      screen.getByText('In Stock'),
    ).toHaveClass('text-bg-success')
  })

  it('displays low-stock status', () => {
    render(
      <StockStatusBadge status="low_stock" />,
    )

    expect(
      screen.getByText('Low Stock'),
    ).toHaveClass('text-bg-warning')
  })

  it('displays out-of-stock status', () => {
    render(
      <StockStatusBadge status="out_of_stock" />,
    )

    expect(
      screen.getByText('Out of Stock'),
    ).toHaveClass('text-bg-danger')
  })

  it('handles unknown statuses', () => {
    render(
      <StockStatusBadge status="invalid" />,
    )

    expect(
      screen.getByText('Unknown'),
    ).toBeInTheDocument()
  })
})