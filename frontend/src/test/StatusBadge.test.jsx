import { describe, expect, it } from 'vitest'
import { render, screen } from '@testing-library/react'
import StatusBadge from '../components/common/StatusBadge'

describe('StatusBadge', () => {
  it('displays pending status', () => {
    render(<StatusBadge status="pending" />)

    expect(
      screen.getByText('pending'),
    ).toHaveClass('text-bg-warning')
  })

  it('displays approved status', () => {
    render(<StatusBadge status="approved" />)

    expect(
      screen.getByText('approved'),
    ).toHaveClass('text-bg-success')
  })

  it('displays rejected status', () => {
    render(<StatusBadge status="rejected" />)

    expect(
      screen.getByText('rejected'),
    ).toHaveClass('text-bg-danger')
  })

  it('handles missing status', () => {
    render(<StatusBadge />)

    expect(
      screen.getByText('Unknown'),
    ).toBeInTheDocument()
  })
})