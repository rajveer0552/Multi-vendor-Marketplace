import { describe, it, expect, vi } from 'vitest';

import { apiRequest } from '../api/client';

import {
  getProducts,
  getProduct,
  createProduct,
  updateProduct,
  deleteProduct,
  deactivateProduct,
  uploadProductImages,
  deleteProductImage,
} from '../api/products';

vi.mock('../api/client', () => ({
  apiRequest: vi.fn(),
}));

describe('Product API', () => {
  it('requests products with pagination', () => {
    getProducts(2);

    expect(apiRequest).toHaveBeenCalledWith('/products?page=2');
  });

  it('requests a product by ID', () => {
    getProduct(1);

    expect(apiRequest).toHaveBeenCalledWith('/products/1');
  });

  it('creates a product', () => {
    const product = { name: 'T-Shirt' };

    createProduct(product);

    expect(apiRequest).toHaveBeenCalledWith('/products', {
      method: 'POST',
      body: JSON.stringify({ product }),
    });
  });

  it('updates a product', () => {
    const product = { price: '599.99' };

    updateProduct(1, product);

    expect(apiRequest).toHaveBeenCalledWith('/products/1', {
      method: 'PATCH',
      body: JSON.stringify({ product }),
    });
  });

  it('deletes a product', () => {
    deleteProduct(1);

    expect(apiRequest).toHaveBeenCalledWith('/products/1', {
      method: 'DELETE',
    });
  });

  it('deactivates a product', () => {
    deactivateProduct(1);

    expect(apiRequest).toHaveBeenCalledWith(
      '/admin/products/1/deactivate',
      { method: 'PATCH' },
    );
  });

  it('uploads images using FormData', () => {
    const file = new File(['image'], 'product.png', {
      type: 'image/png',
    });

    uploadProductImages(1, [file]);

    const [path, options] = apiRequest.mock.lastCall;

    expect(path).toBe('/products/1/images');
    expect(options.method).toBe('POST');
    expect(options.body).toBeInstanceOf(FormData);
    expect(options.body.getAll('images[]')).toHaveLength(1);
  });

  it('deletes a product image', () => {
    deleteProductImage(1, 2);

    expect(apiRequest).toHaveBeenCalledWith(
      '/products/1/images/2',
      { method: 'DELETE' },
    );
  });
});