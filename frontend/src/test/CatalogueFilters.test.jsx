import { describe, it, expect, vi } from 'vitest'

import { render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'

import CatalogueFilters from '../components/catalogue/CatalogueFilters'

import {
  DEFAULT_FILTERS,
} from '../utils/catalogueFilters'

function renderFilters(onApply = vi.fn()) {
  render(
    <CatalogueFilters
      filters={DEFAULT_FILTERS}
      categories={[{ id: 1, name: 'Clothing' }]}
      vendors={[{ id: 1, store_name: 'Example Store' }]}
      onApply={onApply}
    />,
  )

  return onApply
}

describe('CatalogueFilters', () => {
  it('renders search and filter fields', () => {
    renderFilters()

    expect(
      screen.getByLabelText('Search Products'),
    ).toBeInTheDocument()

    expect(
      screen.getByLabelText('Category'),
    ).toBeInTheDocument()

    expect(
      screen.getByLabelText('Vendor'),
    ).toBeInTheDocument()
  })

  it('submits search filters', async () => {
    const user = userEvent.setup()
    const onApply = renderFilters()

    await user.type(
      screen.getByLabelText('Search Products'),
      'shirt',
    )

    await user.click(
      screen.getByRole('button', { name: 'Apply Filters' }),
    )

    expect(onApply).toHaveBeenCalledWith({
      ...DEFAULT_FILTERS,
      search: 'shirt',
    })
  })

  it('submits category filters', async () => {
    const user = userEvent.setup()
    const onApply = renderFilters()

    await user.selectOptions(
      screen.getByLabelText('Category'),
      '1',
    )

    await user.click(
      screen.getByRole('button', { name: 'Apply Filters' }),
    )

    expect(onApply).toHaveBeenCalledWith({
      ...DEFAULT_FILTERS,
      category_id: '1',
    })
  })

  it('clears filters', async () => {
    const user = userEvent.setup()
    const onApply = renderFilters()

    await user.type(
      screen.getByLabelText('Search Products'),
      'shirt',
    )

    await user.click(
      screen.getByRole('button', { name: 'Clear Filters' }),
    )

    expect(onApply).toHaveBeenCalledWith(DEFAULT_FILTERS)

    expect(
      screen.getByLabelText('Search Products'),
    ).toHaveValue('')
  })

  it('rejects invalid price ranges', async () => {
    const user = userEvent.setup()
    const onApply = renderFilters()

    await user.type(
      screen.getByLabelText('Minimum Price (₹)'),
      '500',
    )

    await user.type(
      screen.getByLabelText('Maximum Price (₹)'),
      '100',
    )

    await user.click(
      screen.getByRole('button', { name: 'Apply Filters' }),
    )

    expect(
      screen.getByText(
        'Maximum price must be greater than or equal to minimum price',
      ),
    ).toBeInTheDocument()

    expect(onApply).not.toHaveBeenCalled()
  })
})