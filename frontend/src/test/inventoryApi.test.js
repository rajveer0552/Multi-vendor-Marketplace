import {
  describe,
  it,
  expect,
  vi,
} from 'vitest'

import { apiRequest } from '../api/client'

import {
  getInventories,
  getInventory,
  adjustStock,
  updateStockThreshold,
  getInventoryMovements,
} from '../api/inventories'

vi.mock('../api/client', () => ({
  apiRequest: vi.fn(),
}))

describe('Inventory API', () => {
  it('fetches inventories', async () => {
    await getInventories()

    expect(apiRequest).toHaveBeenCalledWith(
      '/inventories?page=1',
    )
  })

  it('fetches a specific inventory page', async () => {
    await getInventories(2)

    expect(apiRequest).toHaveBeenCalledWith(
      '/inventories?page=2',
    )
  })

  it('filters inventories by stock status', async () => {
    await getInventories(1, 'low_stock')

    expect(apiRequest).toHaveBeenCalledWith(
      '/inventories?page=1&stock_status=low_stock',
    )
  })

  it('fetches inventory details', async () => {
    await getInventory(10)

    expect(apiRequest).toHaveBeenCalledWith(
      '/inventories/10',
    )
  })

  it('adjusts stock', async () => {
    const adjustment = {
      movement_type: 'stock_in',
      quantity: 20,
      reason: 'New stock',
    }

    await adjustStock(10, adjustment)

    expect(apiRequest).toHaveBeenCalledWith(
      '/inventories/10/adjust',
      {
        method: 'POST',
        body: JSON.stringify({ adjustment }),
      },
    )
  })

  it('updates the low-stock threshold', async () => {
    await updateStockThreshold(10, 25)

    expect(apiRequest).toHaveBeenCalledWith(
      '/inventories/10',
      {
        method: 'PATCH',
        body: JSON.stringify({
          inventory: {
            low_stock_threshold: 25,
          },
        }),
      },
    )
  })

  it('fetches stock movement history', async () => {
    await getInventoryMovements(10, 2)

    expect(apiRequest).toHaveBeenCalledWith(
      '/inventories/10/movements?page=2',
    )
  })
})