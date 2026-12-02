import { useEffect, useState } from 'react'

import {
  getInventoryMovements,
} from '../../api/inventories'

import ErrorAlert from '../common/ErrorAlert'
import Loader from '../common/Loader'
import Pagination from '../common/Pagination'

export default function InventoryMovements({
  inventoryId,
  revision,
}) {
  const [movements, setMovements] = useState([])
  const [pagination, setPagination] = useState(null)
  const [page, setPage] = useState(1)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function loadMovements() {
      setLoading(true)
      setError('')

      try {
        const response = await getInventoryMovements(
          inventoryId,
          page,
        )

        if (active) {
          setMovements(response.movements)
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

    loadMovements()

    return () => {
      active = false
    }
  }, [inventoryId, page, revision])

  return (
    <div className="card shadow-sm mt-4">
      <div className="card-body">
        <h2 className="h5 mb-3">
          Stock Movement History
        </h2>

        {error && (
          <ErrorAlert message={error} />
        )}

        {loading ? (
          <Loader />
        ) : movements.length === 0 ? (
          <p className="text-muted mb-0">
            No stock movements recorded yet.
          </p>
        ) : (
          <>
            <div className="table-responsive">
              <table className="table table-hover align-middle">
                <thead className="table-light">
                  <tr>
                    <th>Date</th>
                    <th>Type</th>
                    <th>Quantity</th>
                    <th>Before</th>
                    <th>After</th>
                    <th>Reason</th>
                    <th>Performed By</th>
                  </tr>
                </thead>

                <tbody>
                  {movements.map(movement => (
                    <tr key={movement.id}>
                      <td>
                        {new Date(
                          movement.created_at,
                        ).toLocaleString()}
                      </td>

                      <td>
                        <span
                          className={`badge ${
                            movement.movement_type === 'stock_in'
                              ? 'text-bg-success'
                              : 'text-bg-danger'
                          }`}
                        >
                          {movement.movement_type === 'stock_in'
                            ? 'Stock In'
                            : 'Stock Out'}
                        </span>
                      </td>

                      <td
                        className={
                          movement.movement_type === 'stock_in'
                            ? 'text-success fw-semibold'
                            : 'text-danger fw-semibold'
                        }
                      >
                        {movement.movement_type === 'stock_in'
                          ? '+'
                          : '-'}
                        {movement.quantity}
                      </td>

                      <td>{movement.quantity_before}</td>
                      <td>{movement.quantity_after}</td>

                      <td className="inventory-movement-reason">
                        {movement.reason}
                      </td>

                      <td>{movement.performed_by.name}</td>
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
  )
}