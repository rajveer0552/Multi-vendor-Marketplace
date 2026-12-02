import {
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

import StockAdjustmentForm from '../components/inventory/StockAdjustmentForm'

const inventory = {
  id: 1,
  quantity: 100,
  reserved_quantity: 20,
  available_quantity: 80,
}

describe('StockAdjustmentForm', () => {
  it('renders the adjustment form', () => {
    render(
      <StockAdjustmentForm
        inventory={inventory}
        onSubmit={vi.fn()}
      />,
    )

    expect(
      screen.getByLabelText('Movement Type'),
    ).toBeInTheDocument()

    expect(
      screen.getByLabelText('Quantity'),
    ).toBeInTheDocument()

    expect(
      screen.getByLabelText('Reason'),
    ).toBeInTheDocument()
  })

  it('validates required fields', async () => {
    const user = userEvent.setup()
    const onSubmit = vi.fn()

    render(
      <StockAdjustmentForm
        inventory={inventory}
        onSubmit={onSubmit}
      />,
    )

    await user.click(
      screen.getByRole('button', { name: 'Update Stock' }),
    )

    expect(
      screen.getByText('Reason is required'),
    ).toBeInTheDocument()

    expect(onSubmit).not.toHaveBeenCalled()
  })

  it('submits valid stock adjustments', async () => {
    const user = userEvent.setup()
    const onSubmit = vi.fn().mockResolvedValue({})

    render(
      <StockAdjustmentForm
        inventory={inventory}
        onSubmit={onSubmit}
      />,
    )

    await user.type(
      screen.getByLabelText('Quantity'),
      '25',
    )

    await user.type(
      screen.getByLabelText('Reason'),
      'New warehouse stock',
    )

    await user.click(
      screen.getByRole('button', { name: 'Update Stock' }),
    )

    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledWith({
        movement_type: 'stock_in',
        quantity: 25,
        reason: 'New warehouse stock',
      })
    })
  })

  it('rejects stock removal exceeding available quantity', async () => {
    const user = userEvent.setup()
    const onSubmit = vi.fn()

    render(
      <StockAdjustmentForm
        inventory={inventory}
        onSubmit={onSubmit}
      />,
    )

    await user.selectOptions(
      screen.getByLabelText('Movement Type'),
      'stock_out',
    )

    await user.type(
      screen.getByLabelText('Quantity'),
      '81',
    )

    await user.type(
      screen.getByLabelText('Reason'),
      'Damaged stock',
    )

    await user.click(
      screen.getByRole('button', { name: 'Update Stock' }),
    )

    expect(
      screen.getByText('Quantity exceeds available stock'),
    ).toBeInTheDocument()

    expect(onSubmit).not.toHaveBeenCalled()
  })

  it('displays server errors', async () => {
    const user = userEvent.setup()

    const onSubmit = vi.fn().mockRejectedValue(
      new Error('Unable to update stock'),
    )

    render(
      <StockAdjustmentForm
        inventory={inventory}
        onSubmit={onSubmit}
      />,
    )

    await user.type(
      screen.getByLabelText('Quantity'),
      '10',
    )

    await user.type(
      screen.getByLabelText('Reason'),
      'New stock',
    )

    await user.click(
      screen.getByRole('button', { name: 'Update Stock' }),
    )

    expect(
      await screen.findByText('Unable to update stock'),
    ).toBeInTheDocument()
  })
})