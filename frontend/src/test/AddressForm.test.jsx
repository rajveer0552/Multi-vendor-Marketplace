import { describe, it, expect, vi } from 'vitest'
import { render, screen, fireEvent, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'

import AddressForm from '../components/addresses/AddressForm'

const VALID_VALUES = {
  full_name: 'Rahul Sharma',
  phone: '9876543210',
  address_line_1: '123 MG Road',
  address_line_2: '',
  city: 'Mumbai',
  state: 'Maharashtra',
  postal_code: '400001',
  country: 'IN',
}

function renderForm(props = {}) {
  const defaults = {
    onSubmit: vi.fn(),
    onCancel: vi.fn(),
    busy: false,
  }
  render(<AddressForm {...defaults} {...props} />)
  return { onSubmit: props.onSubmit || defaults.onSubmit }
}

describe('AddressForm', () => {
  it('renders all form fields', () => {
    renderForm()
    expect(screen.getByLabelText(/Full Name/i)).toBeInTheDocument()
    expect(screen.getByLabelText(/Phone/i)).toBeInTheDocument()
    expect(screen.getByLabelText(/Address Line 1/i)).toBeInTheDocument()
    expect(screen.getByLabelText(/Address Line 2/i)).toBeInTheDocument()
    expect(screen.getByLabelText(/City/i)).toBeInTheDocument()
    expect(screen.getByLabelText(/State/i)).toBeInTheDocument()
    expect(screen.getByLabelText(/PIN Code/i)).toBeInTheDocument()
    expect(screen.getByLabelText(/Country/i)).toBeInTheDocument()
  })

  it('renders with initial values when provided', () => {
    renderForm({ initialValues: VALID_VALUES })

    expect(screen.getByDisplayValue('Rahul Sharma')).toBeInTheDocument()
    expect(screen.getByDisplayValue('9876543210')).toBeInTheDocument()
    expect(screen.getByDisplayValue('400001')).toBeInTheDocument()
  })

  it('renders a custom submit label', () => {
    renderForm({ submitLabel: 'Update Address' })
    expect(screen.getByRole('button', { name: 'Update Address' })).toBeInTheDocument()
  })

  it('calls onCancel when Cancel is clicked', () => {
    const onCancel = vi.fn()
    renderForm({ onCancel })
    fireEvent.click(screen.getByRole('button', { name: 'Cancel' }))
    expect(onCancel).toHaveBeenCalled()
  })

  it('shows validation errors on submit with empty form', async () => {
    renderForm()
    fireEvent.click(screen.getByRole('button', { name: 'Save Address' }))

    await waitFor(() => {
      expect(screen.getByText('Full name is required')).toBeInTheDocument()
    })
  })

  it('calls onSubmit with values when form is valid', async () => {
    const onSubmit = vi.fn()
    renderForm({ initialValues: VALID_VALUES, onSubmit })

    fireEvent.click(screen.getByRole('button', { name: 'Save Address' }))

    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledWith(expect.objectContaining({
        full_name: 'Rahul Sharma',
        phone: '9876543210',
        postal_code: '400001',
      }))
    })
  })

  it('shows phone validation error on blur with invalid value', async () => {
    renderForm()
    const phoneInput = screen.getByLabelText(/Phone/i)
    await userEvent.type(phoneInput, '123')
    fireEvent.blur(phoneInput)

    await waitFor(() => {
      expect(screen.getByText(/valid Indian mobile number/i)).toBeInTheDocument()
    })
  })

  it('shows postal code error on blur with invalid value', async () => {
    renderForm()
    const postalInput = screen.getByLabelText(/PIN Code/i)
    await userEvent.type(postalInput, 'ABC')
    fireEvent.blur(postalInput)

    await waitFor(() => {
      expect(screen.getByText(/6-digit Indian PIN code/i)).toBeInTheDocument()
    })
  })

  it('disables all inputs and buttons when busy', () => {
    renderForm({ busy: true })
    screen.getAllByRole('textbox').forEach(input => {
      expect(input).toBeDisabled()
    })
    expect(screen.getByRole('button', { name: 'Saving…' })).toBeDisabled()
  })

  it('does not call onSubmit when form has errors', async () => {
    const onSubmit = vi.fn()
    renderForm({ initialValues: { ...VALID_VALUES, phone: 'bad' }, onSubmit })

    fireEvent.click(screen.getByRole('button', { name: 'Save Address' }))

    await waitFor(() => {
      expect(onSubmit).not.toHaveBeenCalled()
    })
  })
})
