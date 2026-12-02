import { describe, it, expect, vi } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';

import ProductForm from '../components/products/ProductForm';

const categories = [
  { id: 1, name: 'Clothing', active: true },
];

describe('ProductForm', () => {
  it('renders product form fields', () => {
    render(
      <ProductForm
        categories={categories}
        onSubmit={vi.fn()}
      />,
    );

    expect(screen.getByLabelText('Product Name')).toBeInTheDocument();
    expect(screen.getByLabelText('SKU')).toBeInTheDocument();
    expect(screen.getByLabelText('Price (INR)')).toBeInTheDocument();
    expect(screen.getByLabelText('Category')).toBeInTheDocument();
    expect(screen.getByLabelText('Description')).toBeInTheDocument();
  });

  it('validates required fields before submission', async () => {
    const user = userEvent.setup();
    const onSubmit = vi.fn();

    render(
      <ProductForm
        categories={categories}
        onSubmit={onSubmit}
      />,
    );

    await user.click(screen.getByRole('button', {
      name: 'Save Product',
    }));

    expect(screen.getByText('Product name is required')).toBeInTheDocument();
    expect(onSubmit).not.toHaveBeenCalled();
  });

  it('submits valid product details', async () => {
    const user = userEvent.setup();
    const onSubmit = vi.fn().mockResolvedValue({});

    render(
      <ProductForm
        categories={categories}
        onSubmit={onSubmit}
      />,
    );

    await user.type(screen.getByLabelText('Product Name'), 'Cotton T-Shirt');
    await user.type(screen.getByLabelText('SKU'), 'tshirt-001');
    await user.type(screen.getByLabelText('Price (INR)'), '499.99');
    await user.selectOptions(screen.getByLabelText('Category'), '1');
    await user.type(screen.getByLabelText('Description'), 'Premium cotton');

    await user.click(screen.getByRole('button', {
      name: 'Save Product',
    }));

    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledWith({
        name: 'Cotton T-Shirt',
        sku: 'TSHIRT-001',
        description: 'Premium cotton',
        price: '499.99',
        category_id: 1,
        status: 'draft',
      });
    });
  });

  it('displays existing product details in edit mode', () => {
    render(
      <ProductForm
        categories={categories}
        onSubmit={vi.fn()}
        product={{
          name: 'Existing Product',
          sku: 'SKU-001',
          description: 'Existing description',
          price: '100',
          category_id: 1,
          status: 'active',
        }}
      />,
    );

    expect(screen.getByLabelText('Product Name')).toHaveValue('Existing Product');
    expect(screen.getByLabelText('Status')).toHaveValue('active');
  });
});