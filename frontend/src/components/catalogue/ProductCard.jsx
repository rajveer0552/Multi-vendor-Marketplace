import { Link } from 'react-router-dom'

import StockStatusBadge from '../inventory/StockStatusBadge'
import AddToCartButton from '../cart/AddToCartButton'

export default function ProductCard({ product }) {
  const image = product.images?.[0]

  const price = new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: product.currency || 'INR',
  }).format(Number(product.price))

  return (
    <article className="card catalogue-product-card h-100 shadow-sm">
      <Link
        to={`/products/${product.id}`}
        className="catalogue-image-link"
      >
        {image ? (
          <img
            src={image.url}
            alt={product.name}
            className="catalogue-product-image"
            loading="lazy"
          />
        ) : (
          <div className="catalogue-image-placeholder">
            No Image Available
          </div>
        )}
      </Link>

      <div className="card-body d-flex flex-column">
        <p className="text-muted small mb-1">
          {product.category.name}
        </p>

        <h2 className="h5 catalogue-product-name">
          <Link
            to={`/products/${product.id}`}
            className="text-decoration-none text-dark"
          >
            {product.name}
          </Link>
        </h2>

        <p className="small text-muted mb-2">
          Sold by {product.vendor.store_name}
        </p>

        <p className="catalogue-price mb-2">
          {price}
        </p>

        <div className="mb-3">
          <StockStatusBadge status={product.availability} />
        </div>

        <div className="d-grid gap-2 mt-auto">
          <Link
            to={`/products/${product.id}`}
            className="btn btn-outline-primary"
          >
            View Details
          </Link>

          <AddToCartButton product={product} />
        </div>
      </div>
    </article>
  )
}