import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'

import { getInventories } from '../../api/inventories'

import ErrorAlert from '../common/ErrorAlert'
import Loader from '../common/Loader'
import Pagination from '../common/Pagination'
import StockStatusBadge from './StockStatusBadge'

import '../../styles/inventory.css'

export default function InventoryList({
  isAdmin = false,
}) {
  const [inventories, setInventories] = useState([])
  const [pagination, setPagination] = useState(null)
  const [page, setPage] = useState(1)
  const [stockStatus, setStockStatus] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function loadInventories() {
      setLoading(true)
      setError('')

      try {
        const response = await getInventories(
          page,
          stockStatus,
        )

        if (active) {
          setInventories(response.inventories)
          setPagination(response.pagination)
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

    loadInventories()

    return () => {
      active = false
    }
  }, [page, stockStatus])

  const basePath = isAdmin
    ? '/admin/inventory'
    : '/vendor/inventory'

  function handleFilterChange(event) {
    setStockStatus(event.target.value)
    setPage(1)
  }

  return (
    <div className="container py-4">
      <div className="mb-4">
        <h1 className="h3">
          {isAdmin
            ? 'Marketplace Inventory'
            : 'Inventory Management'}
        </h1>

        <p className="text-muted">
          {isAdmin
            ? 'Monitor inventory across all marketplace vendors.'
            : 'Manage stock quantities and product availability.'}
        </p>
      </div>

      {error && (
        <ErrorAlert message={error} />
      )}

      <div className="card shadow-sm">
        <div className="card-body">
          <div className="row align-items-end mb-4">
            <div className="col-md-4">
              <label
                htmlFor="stock_status"
                className="form-label"
              >
                Filter by Stock Status
              </label>

              <select
                id="stock_status"
                className="form-select"
                value={stockStatus}
                onChange={handleFilterChange}
              >
                <option value="">
                  All Stock Statuses
                </option>

                <option value="in_stock">
                  In Stock
                </option>

                <option value="low_stock">
                  Low Stock
                </option>

                <option value="out_of_stock">
                  Out of Stock
                </option>
              </select>
            </div>

            {pagination && !loading && (
              <div className="col-md-8 text-md-end mt-3 mt-md-0">
                <span className="text-muted">
                  {pagination.total_count} inventory records
                </span>
              </div>
            )}
          </div>

          {loading ? (
            <Loader />
          ) : inventories.length === 0 ? (
            <div className="text-center py-5">
              <h2 className="h5">
                No inventory records found
              </h2>

              <p className="text-muted">
                {stockStatus
                  ? 'Try selecting a different stock status.'
                  : 'Inventory records are created automatically for products.'}
              </p>

              {!isAdmin && !stockStatus && (
                <Link
                  to="/vendor/products/new"
                  className="btn btn-primary"
                >
                  Add Product
                </Link>
              )}
            </div>
          ) : (
            <>
              <div className="table-responsive">
                <table className="table table-hover align-middle inventory-table">
                  <thead className="table-light">
                    <tr>
                      <th>Product</th>

                      {isAdmin && <th>Vendor</th>}

                      <th>SKU</th>
                      <th>Total Stock</th>
                      <th>Reserved</th>
                      <th>Available</th>
                      <th>Threshold</th>
                      <th>Status</th>
                      <th>Action</th>
                    </tr>
                  </thead>

                  <tbody>
                    {inventories.map(inventory => (
                      <tr key={inventory.id}>
                        <td className="fw-semibold">
                          {inventory.product.name}
                        </td>

                        {isAdmin && (
                          <td>
                            {inventory.vendor.store_name}
                          </td>
                        )}

                        <td>{inventory.product.sku}</td>

                        <td>{inventory.quantity}</td>

                        <td>{inventory.reserved_quantity}</td>

                        <td className="fw-semibold">
                          {inventory.available_quantity}
                        </td>

                        <td>
                          {inventory.low_stock_threshold}
                        </td>

                        <td>
                          <StockStatusBadge
                            status={inventory.stock_status}
                          />
                        </td>

                        <td>
                          <Link
                            to={`${basePath}/${inventory.id}`}
                            className="btn btn-sm btn-outline-primary"
                          >
                            {isAdmin ? 'View' : 'Manage'}
                          </Link>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              {pagination && (
                <Pagination
                  pagination={pagination}
                  onPageChange={setPage}
                />
              )}
            </>
          )}
        </div>
      </div>
    </div>
  )
}