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

import StockThresholdForm from '../components/inventory/StockThresholdForm'

const inventory = {
  id: 1,
  low_stock_threshold: 10,
}

describe('StockThresholdForm', () => {
  it('displays the current threshold', () => {
    render(
      <StockThresholdForm
        inventory={inventory}
        onSubmit={vi.fn()}
      />,
    )

    expect(
      screen.getByLabelText('Low-stock Threshold'),
    ).toHaveValue(10)
  })

  it('submits a valid threshold', async () => {
    const user = userEvent.setup()
    const onSubmit = vi.fn().mockResolvedValue({})

    render(
      <StockThresholdForm
        inventory={inventory}
        onSubmit={onSubmit}
      />,
    )

    const input = screen.getByLabelText(
      'Low-stock Threshold',
    )

    await user.clear(input)
    await user.type(input, '25')

    await user.click(
      screen.getByRole('button', { name: 'Save Threshold' }),
    )

    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledWith(25)
    })
  })

  it('rejects negative thresholds', async () => {
    const user = userEvent.setup()
    const onSubmit = vi.fn()

    render(
      <StockThresholdForm
        inventory={inventory}
        onSubmit={onSubmit}
      />,
    )

    const input = screen.getByLabelText(
      'Low-stock Threshold',
    )

    await user.clear(input)
    await user.type(input, '-5')

    await user.click(
      screen.getByRole('button', { name: 'Save Threshold' }),
    )

    expect(
      screen.getByText(
        'Enter a valid non-negative whole number',
      ),
    ).toBeInTheDocument()

    expect(onSubmit).not.toHaveBeenCalled()
  })
})