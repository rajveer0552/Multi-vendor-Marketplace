import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'

import {
  getCatalogueProducts,
  getCatalogueCategories,
} from '../api/catalogue'

import ProductCard from '../components/catalogue/ProductCard'
import Loader from '../components/common/Loader'
import ErrorAlert from '../components/common/ErrorAlert'

import useAuth from '../hooks/useAuth'

import '../styles/catalogue.css'

export default function Home() {
  const { user } = useAuth()

  const [products, setProducts] = useState([])
  const [categories, setCategories] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function loadHome() {
      try {
        const [productResponse, categoryResponse] = await Promise.all([
          getCatalogueProducts({ sort: 'newest' }),
          getCatalogueCategories(),
        ])

        if (active) {
          setProducts(productResponse.products.slice(0, 8))
          setCategories(categoryResponse.categories)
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

    loadHome()

    return () => {
      active = false
    }
  }, [])

  return (
    <main className="container py-4">
      <section className="catalogue-hero text-center mb-5">
        <p className="text-primary fw-semibold">
          YOUR MULTI-VENDOR MARKETPLACE
        </p>

        <h1 className="display-5 fw-bold">
          Discover Great Products From Trusted Vendors
        </h1>

        <p className="lead text-muted mt-3">
          Explore a wide range of products from independent sellers.
        </p>

        <div className="d-flex justify-content-center flex-wrap gap-3 mt-4">
          <Link
            to="/products"
            className="btn btn-primary btn-lg"
          >
            Explore Products
          </Link>

          {!user && (
            <Link
              to="/register"
              className="btn btn-outline-primary btn-lg"
            >
              Create Account
            </Link>
          )}

          {user?.role === 'customer' && (
            <Link
              to="/customer/become-vendor"
              className="btn btn-outline-primary btn-lg"
            >
              Become a Vendor
            </Link>
          )}
        </div>
      </section>

      {error && (
        <ErrorAlert message={error} />
      )}

      {loading ? (
        <Loader />
      ) : (
        <>
          {categories.length > 0 && (
            <section className="mb-5">
              <h2 className="h3 mb-4">Shop by Category</h2>

              <div className="row g-3">
                {categories.map(category => (
                  <div
                    key={category.id}
                    className="col-6 col-md-4 col-lg-3"
                  >
                    <Link
                      to={`/products?category_id=${category.id}`}
                      className="catalogue-category-link h-100"
                    >
                      <h3 className="h6 mb-0">
                        {category.name}
                      </h3>
                    </Link>
                  </div>
                ))}
              </div>
            </section>
          )}

          <section className="mb-5">
            <div className="d-flex flex-wrap align-items-center justify-content-between mb-4">
              <h2 className="h3 mb-0">Latest Products</h2>

              <Link to="/products" className="btn btn-outline-primary">
                View All Products
              </Link>
            </div>

            {products.length === 0 ? (
              <p className="text-muted">
                New products will appear here soon.
              </p>
            ) : (
              <div className="row g-3">
                {products.map(product => (
                  <div
                    key={product.id}
                    className="col-sm-6 col-lg-3"
                  >
                    <ProductCard product={product} />
                  </div>
                ))}
              </div>
            )}
          </section>
        </>
      )}

      <section className="bg-light rounded p-4 p-md-5 text-center">
        <h2 className="h3">Grow Your Business With Us</h2>

        <p className="text-muted">
          Join our marketplace and showcase your products to customers.
        </p>

        {!user && (
          <Link to="/register" className="btn btn-primary">
            Get Started
          </Link>
        )}

        {user?.role === 'customer' && (
          <Link
            to="/customer/become-vendor"
            className="btn btn-primary"
          >
            Apply as a Vendor
          </Link>
        )}

        {user?.role === 'vendor' && (
          <Link
            to="/vendor/dashboard"
            className="btn btn-primary"
          >
            Vendor Dashboard
          </Link>
        )}
      </section>
    </main>
  )
}