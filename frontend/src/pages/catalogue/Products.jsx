import { useEffect, useState } from 'react'
import { useSearchParams } from 'react-router-dom'

import {
  getCatalogueProducts,
  getCatalogueCategories,
  getCatalogueVendors,
} from '../../api/catalogue'

import {
  DEFAULT_FILTERS,
  readCatalogueFilters,
  buildCatalogueParams,
} from '../../utils/catalogueFilters'

import ProductCard from '../../components/catalogue/ProductCard'
import CatalogueFilters from '../../components/catalogue/CatalogueFilters'

import ErrorAlert from '../../components/common/ErrorAlert'
import Loader from '../../components/common/Loader'
import Pagination from '../../components/common/Pagination'

import '../../styles/catalogue.css'

export default function Products() {
  const [searchParams, setSearchParams] = useSearchParams()

  const [products, setProducts] = useState([])
  const [categories, setCategories] = useState([])
  const [vendors, setVendors] = useState([])
  const [pagination, setPagination] = useState(null)

  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [filterError, setFilterError] = useState('')

  const query = searchParams.toString()

  const filters = readCatalogueFilters(searchParams)

  const rawPage = Number(searchParams.get('page') || 1)

  const page = Number.isSafeInteger(rawPage) && rawPage > 0
    ? Math.min(rawPage, 10000)
    : 1

  useEffect(() => {
    let active = true

    async function loadFilterOptions() {
      try {
        const [categoryResponse, vendorResponse] = await Promise.all([
          getCatalogueCategories(),
          getCatalogueVendors(),
        ])

        if (active) {
          setCategories(categoryResponse.categories)
          setVendors(vendorResponse.vendors)
        }
      } catch (error) {
        if (active) {
          setFilterError(error.message)
        }
      }
    }

    loadFilterOptions()

    return () => {
      active = false
    }
  }, [])

  useEffect(() => {
    let active = true

    async function loadProducts() {
      setLoading(true)
      setError('')

      try {
        const currentParams = new URLSearchParams(query)

        const response = await getCatalogueProducts(
          Object.fromEntries(currentParams.entries()),
        )

        if (active) {
          setProducts(response.products)
          setPagination(response.pagination)
        }
      } catch (error) {
        if (active) {
          setProducts([])
          setPagination(null)
          setError(error.message)
        }
      } finally {
        if (active) {
          setLoading(false)
        }
      }
    }

    loadProducts()

    return () => {
      active = false
    }
  }, [query])

  function handleApplyFilters(values) {
    setSearchParams(buildCatalogueParams(values))
  }

  function handlePageChange(nextPage) {
    setSearchParams(
      buildCatalogueParams(filters, nextPage),
    )

    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  function handleClearFilters() {
    setSearchParams(
      buildCatalogueParams(DEFAULT_FILTERS),
    )
  }

  return (
    <main className="container py-4">
      <header className="mb-4">
        <h1 className="h2">Explore Our Products</h1>

        <p className="text-muted">
          Discover products from trusted marketplace vendors.
        </p>
      </header>

      <div className="row g-4">
        <div className="col-lg-3">
          {filterError && (
            <ErrorAlert message={filterError} />
          )}

          <CatalogueFilters
            key={JSON.stringify(filters)}
            filters={filters}
            categories={categories}
            vendors={vendors}
            onApply={handleApplyFilters}
          />
        </div>

        <div className="col-lg-9">
          {error && (
            <ErrorAlert message={error} />
          )}

          {loading ? (
            <Loader />
          ) : error ? null : (
            <>
              <div className="d-flex justify-content-between mb-3">
                <span className="text-muted">
                  {pagination?.total_count || 0} products found
                </span>

                {pagination?.total_pages > 1 && (
                  <span className="text-muted">
                    Page {pagination.page} of {pagination.total_pages}
                  </span>
                )}
              </div>

              {products.length === 0 ? (
                <div className="card shadow-sm text-center py-5">
                  <div className="card-body">
                    <h2 className="h4">No Products Found</h2>

                    <p className="text-muted">
                      Try changing your search or filters.
                    </p>

                    <button
                      type="button"
                      className="btn btn-primary"
                      onClick={
                        page > 1
                          ? () => handlePageChange(1)
                          : handleClearFilters
                      }
                    >
                      {page > 1 ? 'First Page' : 'Clear Filters'}
                    </button>
                  </div>
                </div>
              ) : (
                <>
                  <div className="row g-3">
                    {products.map(product => (
                      <div
                        key={product.id}
                        className="col-sm-6 col-xl-4"
                      >
                        <ProductCard product={product} />
                      </div>
                    ))}
                  </div>

                  {pagination && (
                    <div className="mt-4">
                      <Pagination
                        pagination={pagination}
                        onPageChange={handlePageChange}
                      />
                    </div>
                  )}
                </>
              )}
            </>
          )}
        </div>
      </div>
    </main>
  )
}