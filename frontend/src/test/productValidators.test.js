import { describe, it, expect } from 'vitest';

import {
  validateProduct,
  sanitizeProduct,
  validateImages,
} from '../utils/productValidators';

const validProduct = {
  name: 'Cotton T-Shirt',
  sku: 'TSHIRT-001',
  description: 'Premium cotton T-shirt',
  price: '499.99',
  category_id: '1',
  status: 'draft',
};

describe('validateProduct', () => {
  it('accepts valid product attributes', () => {
    expect(validateProduct(validProduct)).toEqual({});
  });

  it('requires a product name', () => {
    const errors = validateProduct({
      ...validProduct,
      name: '',
    });

    expect(errors.name).toBeDefined();
  });

  it('requires a SKU', () => {
    const errors = validateProduct({
      ...validProduct,
      sku: '',
    });

    expect(errors.sku).toBeDefined();
  });

  it('rejects invalid SKU characters', () => {
    const errors = validateProduct({
      ...validProduct,
      sku: 'SKU 001!',
    });

    expect(errors.sku).toBeDefined();
  });

  it('rejects zero price', () => {
    const errors = validateProduct({
      ...validProduct,
      price: '0',
    });

    expect(errors.price).toBeDefined();
  });

  it('rejects negative price', () => {
    const errors = validateProduct({
      ...validProduct,
      price: '-100',
    });

    expect(errors.price).toBeDefined();
  });

  it('rejects excessive decimal precision', () => {
    const errors = validateProduct({
      ...validProduct,
      price: '10.123',
    });

    expect(errors.price).toBeDefined();
  });

  it('requires a category', () => {
    const errors = validateProduct({
      ...validProduct,
      category_id: '',
    });

    expect(errors.category_id).toBeDefined();
  });

  it('rejects invalid status', () => {
    const errors = validateProduct({
      ...validProduct,
      status: 'unknown',
    });

    expect(errors.status).toBeDefined();
  });
});

describe('sanitizeProduct', () => {
  it('normalizes product attributes', () => {
    const result = sanitizeProduct({
      ...validProduct,
      name: '  Cotton T-Shirt  ',
      sku: 'tshirt-001',
    });

    expect(result.name).toBe('Cotton T-Shirt');
    expect(result.sku).toBe('TSHIRT-001');
    expect(result.category_id).toBe(1);
  });
});

describe('validateImages', () => {
  it('accepts a valid PNG image', () => {
    const file = new File(['image'], 'product.png', {
      type: 'image/png',
    });

    expect(validateImages([file])).toBe('');
  });

  it('rejects unsupported file types', () => {
    const file = new File(['text'], 'product.txt', {
      type: 'text/plain',
    });

    expect(validateImages([file])).not.toBe('');
  });

  it('rejects more than five images', () => {
    const file = new File(['image'], 'product.png', {
      type: 'image/png',
    });

    expect(validateImages([file], 5)).not.toBe('');
  });

  it('rejects images larger than five MB', () => {
    const file = new File(
      [new Uint8Array(6 * 1024 * 1024)],
      'large.png',
      { type: 'image/png' },
    );

    expect(validateImages([file])).not.toBe('');
  });
});