import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';

import ProductStatusBadge from '../components/products/ProductStatusBadge';

describe('ProductStatusBadge', () => {
  it('renders draft status', () => {
    render(<ProductStatusBadge status="draft" />);

    expect(screen.getByText('draft')).toHaveClass('text-bg-secondary');
  });

  it('renders active status', () => {
    render(<ProductStatusBadge status="active" />);

    expect(screen.getByText('active')).toHaveClass('text-bg-success');
  });

  it('renders inactive status', () => {
    render(<ProductStatusBadge status="inactive" />);

    expect(screen.getByText('inactive')).toHaveClass('text-bg-danger');
  });
});