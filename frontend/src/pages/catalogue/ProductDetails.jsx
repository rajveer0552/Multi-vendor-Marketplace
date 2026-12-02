import { useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'

import { getCatalogueProduct } from '../../api/catalogue'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import StockStatusBadge from '../../components/inventory/StockStatusBadge'
import AddToCartButton from '../../components/cart/AddToCartButton'

import '../../styles/catalogue.css'

export default function ProductDetails() {
  const { id } = useParams()

  const [product, setProduct] = useState(null)
  const [selectedImage, setSelectedImage] = useState(0)
  const [quantity, setQuantity] = useState('1')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function loadProduct() {
      setLoading(true)
      setError('')
      setProduct(null)
      setSelectedImage(0)
      setQuantity('1')

      try {
        const response = await getCatalogueProduct(id)

        if (active) {
          setProduct(response.product)
        }
      } catch (error) {
        if (active) {
          setError(error.message)
        }
      } finally {
        if (active) {
          setLoading(false)
        }
      }
    }

    loadProduct()

    return () => {
      active = false
    }
  }, [id])

  if (loading) {
    return (
      <div className="container py-4">
        <Loader />
      </div>
    )
  }

  if (error || !product) {
    return (
      <div className="container py-4">
        <ErrorAlert message={error || 'Product not found'} />

        <Link to="/products" className="btn btn-primary">
          Back to Products
        </Link>
      </div>
    )
  }

  const images = product.images || []
  const mainImage = images[selectedImage]

  const price = new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: product.currency || 'INR',
  }).format(Number(product.price))

  const outOfStock = product.availability === 'out_of_stock'
  const validQuantity = /^[1-9]\d{0,2}$/.test(quantity)

  return (
    <main className="container py-4">
      <nav aria-label="breadcrumb">
        <ol className="breadcrumb">
          <li className="breadcrumb-item">
            <Link to="/">Home</Link>
          </li>

          <li className="breadcrumb-item">
            <Link to="/products">Products</Link>
          </li>

          <li className="breadcrumb-item active" aria-current="page">
            {product.name}
          </li>
        </ol>
      </nav>

      <div className="row g-5 mt-1">
        <div className="col-lg-6">
          <div className="card shadow-sm">
            {mainImage ? (
              <img
                src={mainImage.url}
                alt={product.name}
                className="catalogue-detail-image"
              />
            ) : (
              <div className="catalogue-detail-placeholder">
                No Image Available
              </div>
            )}
          </div>

          {images.length > 1 && (
            <div className="d-flex flex-wrap gap-2 mt-3">
              {images.map((image, index) => (
                <button
                  key={image.id}
                  type="button"
                  className={`catalogue-thumbnail ${
                    selectedImage === index ? 'selected' : ''
                  }`}
                  onClick={() => setSelectedImage(index)}
                  aria-label={`View product image ${index + 1}`}
                  aria-pressed={selectedImage === index}
                >
                  <img
                    src={image.url}
                    alt={`${product.name} ${index + 1}`}
                  />
                </button>
              ))}
            </div>
          )}
        </div>

        <div className="col-lg-6">
          <Link
            to={`/products?category_id=${product.category.id}`}
            className="text-decoration-none"
          >
            {product.category.name}
          </Link>

          <h1 className="display-6 fw-bold mt-2">
            {product.name}
          </h1>

          <p className="text-muted">
            SKU: {product.sku}
          </p>

          <p className="catalogue-detail-price">
            {price}
          </p>

          <StockStatusBadge status={product.availability} />

          <div className="my-4">
            {!outOfStock && (
              <div className="mb-3">
                <label
                  htmlFor="product-quantity"
                  className="form-label"
                >
                  Quantity
                </label>

                <input
                  id="product-quantity"
                  type="number"
                  min="1"
                  max="999"
                  step="1"
                  value={quantity}
                  className="form-control"
                  style={{ maxWidth: '120px' }}
                  onChange={event => {
                    setQuantity(event.target.value)
                  }}
                />
              </div>
            )}

            {validQuantity ? (
              <AddToCartButton
                product={product}
                quantity={Number(quantity)}
                className="btn btn-primary btn-lg"
              />
            ) : (
              <p className="text-danger">
                Enter a quantity between 1 and 999.
              </p>
            )}
          </div>

          <hr />

          <h2 className="h5">Product Description</h2>

          <p className="catalogue-description">
            {product.description}
          </p>

          <hr />

          <h2 className="h5">Sold By</h2>

          <p>{product.vendor.store_name}</p>

          <Link
            to={`/products?vendor_id=${product.vendor.id}`}
            className="btn btn-outline-primary"
          >
            View More From This Vendor
          </Link>

          <div className="mt-4">
            <Link
              to="/products"
              className="btn btn-outline-secondary"
            >
              Continue Shopping
            </Link>
          </div>
        </div>
      </div>
    </main>
  )
}