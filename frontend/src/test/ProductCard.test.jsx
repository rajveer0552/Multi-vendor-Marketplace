import { describe, it, expect, vi } from 'vitest'

import { render, screen } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'

import ProductCard from '../components/catalogue/ProductCard'

vi.mock('../components/cart/AddToCartButton', () => ({
  default: () => (
    <button type="button">
      Add to Cart
    </button>
  ),
}))

const product = {
  id: 1,
  name: 'Cotton Shirt',
  price: '499.99',
  currency: 'INR',
  availability: 'in_stock',
  category: {
    id: 1,
    name: 'Clothing',
  },
  vendor: {
    id: 1,
    store_name: 'Example Store',
  },
  images: [],
}

function renderProduct(overrides = {}) {
  return render(
    <MemoryRouter>
      <ProductCard product={{ ...product, ...overrides }} />
    </MemoryRouter>,
  )
}

describe('ProductCard', () => {
  it('displays the product name', () => {
    renderProduct()

    expect(screen.getByText('Cotton Shirt')).toBeInTheDocument()
  })

  it('displays the product price', () => {
    renderProduct()

    expect(screen.getByText(/499\.99/)).toBeInTheDocument()
  })

  it('displays the vendor name', () => {
    renderProduct()

    expect(
      screen.getByText('Sold by Example Store'),
    ).toBeInTheDocument()
  })

  it('displays stock availability', () => {
    renderProduct()

    expect(screen.getByText('In Stock')).toBeInTheDocument()
  })

  it('displays out-of-stock status', () => {
    renderProduct({ availability: 'out_of_stock' })

    expect(screen.getByText('Out of Stock')).toBeInTheDocument()
  })

  it('displays an image placeholder', () => {
    renderProduct()

    expect(
      screen.getByText('No Image Available'),
    ).toBeInTheDocument()
  })

  it('displays a product image', () => {
    renderProduct({
      images: [{ id: 1, url: '/product.png' }],
    })

    expect(
      screen.getByRole('img', { name: 'Cotton Shirt' }),
    ).toHaveAttribute('src', '/product.png')
  })

  it('links to product details', () => {
    renderProduct()

    expect(
      screen.getByRole('link', { name: 'View Details' }),
    ).toHaveAttribute('href', '/products/1')
  })
})