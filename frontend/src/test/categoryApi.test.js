import { describe, it, expect, vi } from 'vitest';

import { apiRequest } from '../api/client';

import {
  getCategories,
  getCategory,
  createCategory,
  updateCategory,
  getAllCategories,
} from '../api/categories';

vi.mock('../api/client', () => ({
  apiRequest: vi.fn(),
}));

describe('Category API', () => {
  it('requests categories', () => {
    getCategories(1);

    expect(apiRequest).toHaveBeenCalledWith('/categories?page=1');
  });

  it('requests category details', () => {
    getCategory(1);

    expect(apiRequest).toHaveBeenCalledWith('/categories/1');
  });

  it('creates categories', () => {
    const category = { name: 'Clothing' };

    createCategory(category);

    expect(apiRequest).toHaveBeenCalledWith('/admin/categories', {
      method: 'POST',
      body: JSON.stringify({ category }),
    });
  });

  it('updates categories', () => {
    const category = { active: false };

    updateCategory(1, category);

    expect(apiRequest).toHaveBeenCalledWith('/admin/categories/1', {
      method: 'PATCH',
      body: JSON.stringify({ category }),
    });
  });

  it('collects categories across multiple pages', async () => {
    apiRequest
      .mockResolvedValueOnce({
        categories: [{ id: 1 }],
        pagination: { total_pages: 2 },
      })
      .mockResolvedValueOnce({
        categories: [{ id: 2 }],
        pagination: { total_pages: 2 },
      });

    expect(await getAllCategories()).toEqual([
      { id: 1 },
      { id: 2 },
    ]);
  });
});