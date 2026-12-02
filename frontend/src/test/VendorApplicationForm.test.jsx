import { describe, expect, it, vi } from 'vitest'
import { render, screen, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'

import VendorApplicationForm from '../components/common/VendorApplicationForm'

const profile = {
  business_name: 'Fresh Basket Enterprises',
  store_name: 'Fresh Basket',
  description: 'A grocery store.',
  business_email: 'business@example.com',
  phone_number: '+919876543210',
  address: '123 Market Road',
  city: 'Indore',
  state: 'Madhya Pradesh',
  country: 'India',
  postal_code: '452001',
  status: 'rejected',
}

describe('VendorApplicationForm', () => {
  it('renders business registration fields', () => {
    render(
      <VendorApplicationForm onSubmit={vi.fn()} />,
    )

    expect(
      screen.getByLabelText('Business Name'),
    ).toBeInTheDocument()

    expect(
      screen.getByLabelText('Store Name'),
    ).toBeInTheDocument()
  })

  it('prevents submitting an empty application', async () => {
    const user = userEvent.setup()
    const onSubmit = vi.fn()

    render(
      <VendorApplicationForm onSubmit={onSubmit} />,
    )

    await user.click(
      screen.getByRole('button', {
        name: 'Submit Application',
      }),
    )

    expect(
      screen.getByText('Business name is required'),
    ).toBeInTheDocument()

    expect(onSubmit).not.toHaveBeenCalled()
  })

  it('prefills rejected application details', () => {
    render(
      <VendorApplicationForm
        profile={profile}
        onSubmit={vi.fn()}
      />,
    )

    expect(
      screen.getByLabelText('Store Name'),
    ).toHaveValue('Fresh Basket')
  })

  it('submits corrected application details', async () => {
    const user = userEvent.setup()
    const onSubmit = vi.fn().mockResolvedValue({})

    render(
      <VendorApplicationForm
        profile={profile}
        onSubmit={onSubmit}
      />,
    )

    await user.click(
      screen.getByRole('button', {
        name: 'Resubmit Application',
      }),
    )

    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledWith(
        expect.objectContaining({
          store_name: 'Fresh Basket',
        }),
      )
    })
  })

  it('displays backend validation errors', async () => {
    const user = userEvent.setup()

    const onSubmit = vi.fn().mockRejectedValue(
      new Error('Store name has already been taken'),
    )

    render(
      <VendorApplicationForm
        profile={profile}
        onSubmit={onSubmit}
      />,
    )

    await user.click(
      screen.getByRole('button', {
        name: 'Resubmit Application',
      }),
    )

    expect(
      await screen.findByRole('alert'),
    ).toHaveTextContent(
      'Store name has already been taken',
    )
  })
})