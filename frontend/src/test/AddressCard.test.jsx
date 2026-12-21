import { describe, it, expect, vi } from 'vitest'
import { render, screen, fireEvent } from '@testing-library/react'

import AddressCard from '../components/addresses/AddressCard'

const baseAddress = {
  id: 1,
  full_name: 'Rahul Sharma',
  phone: '9876543210',
  address_line_1: '123 MG Road',
  address_line_2: 'Near Mall',
  city: 'Mumbai',
  state: 'Maharashtra',
  postal_code: '400001',
  country: 'IN',
  default_shipping: false,
  default_billing: false,
}

function renderCard(overrides = {}, handlers = {}) {
  const props = {
    address: { ...baseAddress, ...overrides },
    onEdit: vi.fn(),
    onDelete: vi.fn(),
    onSetDefaultShipping: vi.fn(),
    onSetDefaultBilling: vi.fn(),
    busy: false,
    ...handlers,
  }
  render(<AddressCard {...props} />)
  return props
}

describe('AddressCard', () => {
  it('renders address details', () => {
    renderCard()
    expect(screen.getByText('Rahul Sharma')).toBeInTheDocument()
    expect(screen.getByText('9876543210')).toBeInTheDocument()
    expect(screen.getByText('123 MG Road')).toBeInTheDocument()
    expect(screen.getByText('Near Mall')).toBeInTheDocument()
    expect(screen.getByText(/Mumbai.*Maharashtra.*400001/)).toBeInTheDocument()
  })

  it('shows Default Shipping badge when default_shipping is true', () => {
    renderCard({ default_shipping: true })
    expect(screen.getByText('Default Shipping')).toBeInTheDocument()
  })

  it('shows Default Billing badge when default_billing is true', () => {
    renderCard({ default_billing: true })
    expect(screen.getByText('Default Billing')).toBeInTheDocument()
  })

  it('does not show Default Shipping badge for non-default', () => {
    renderCard({ default_shipping: false })
    expect(screen.queryByText('Default Shipping')).not.toBeInTheDocument()
  })

  it('calls onEdit when Edit is clicked', () => {
    const props = renderCard()
    fireEvent.click(screen.getByRole('button', { name: 'Edit' }))
    expect(props.onEdit).toHaveBeenCalledWith(expect.objectContaining({ id: 1 }))
  })

  it('shows confirmation when Delete is clicked', () => {
    renderCard()
    fireEvent.click(screen.getByRole('button', { name: 'Delete' }))
    expect(screen.getByText('Yes, Delete')).toBeInTheDocument()
  })

  it('calls onDelete after confirming delete', () => {
    const props = renderCard()
    fireEvent.click(screen.getByRole('button', { name: 'Delete' }))
    fireEvent.click(screen.getByRole('button', { name: 'Yes, Delete' }))
    expect(props.onDelete).toHaveBeenCalledWith(1)
  })

  it('cancels delete confirmation', () => {
    renderCard()
    fireEvent.click(screen.getByRole('button', { name: 'Delete' }))
    fireEvent.click(screen.getByRole('button', { name: 'Cancel' }))
    expect(screen.queryByText('Yes, Delete')).not.toBeInTheDocument()
  })

  it('shows Set Default Shipping button when not default', () => {
    renderCard({ default_shipping: false })
    expect(
      screen.getByRole('button', { name: 'Set Default Shipping' }),
    ).toBeInTheDocument()
  })

  it('hides Set Default Shipping button when already default', () => {
    renderCard({ default_shipping: true })
    expect(
      screen.queryByRole('button', { name: 'Set Default Shipping' }),
    ).not.toBeInTheDocument()
  })

  it('calls onSetDefaultShipping when clicked', () => {
    const props = renderCard({ default_shipping: false })
    fireEvent.click(screen.getByRole('button', { name: 'Set Default Shipping' }))
    expect(props.onSetDefaultShipping).toHaveBeenCalledWith(1)
  })

  it('calls onSetDefaultBilling when clicked', () => {
    const props = renderCard({ default_billing: false })
    fireEvent.click(screen.getByRole('button', { name: 'Set Default Billing' }))
    expect(props.onSetDefaultBilling).toHaveBeenCalledWith(1)
  })

  it('disables all buttons when busy', () => {
    renderCard({}, { busy: true })
    screen.getAllByRole('button').forEach(btn => {
      expect(btn).toBeDisabled()
    })
  })

  it('renders without address_line_2 when absent', () => {
    renderCard({ address_line_2: null })
    expect(screen.queryByText('Near Mall')).not.toBeInTheDocument()
  })
})
