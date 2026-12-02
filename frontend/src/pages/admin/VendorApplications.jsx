import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'

import { getVendorApplications } from '../../api/admin'
import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import StatusBadge from '../../components/common/StatusBadge'

const filters = [
  { label: 'All Applications', value: '' },
  { label: 'Pending', value: 'pending' },
  { label: 'Approved', value: 'approved' },
  { label: 'Rejected', value: 'rejected' },
]

export default function VendorApplications() {
  const [profiles, setProfiles] = useState([])
  const [status, setStatus] = useState('pending')
  const [page, setPage] = useState(1)
  const [pagination, setPagination] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function loadApplications() {
      try {
        const response = await getVendorApplications({
          status,
          page,
        })

        if (active) {
          setProfiles(response.vendor_profiles)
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

    loadApplications()

    return () => {
      active = false
    }
  }, [status, page])

  function changeFilter(value) {
    if (value === status && page === 1) {
      return
    }

    setLoading(true)
    setError('')
    setPage(1)
    setStatus(value)
  }

  function changePage(value) {
    setLoading(true)
    setError('')
    setPage(value)
  }

  return (
    <div className="container py-5">
      <div className="dashboard-banner mb-4">
        <h1>Vendor Applications</h1>

        <p className="mb-0">
          Review and manage vendor registration requests.
        </p>
      </div>

      <div className="d-flex flex-wrap gap-2 mb-4">
        {filters.map((filter) => (
          <button
            key={filter.value}
            type="button"
            className={`btn ${
              status === filter.value
                ? 'btn-primary'
                : 'btn-outline-primary'
            }`}
            onClick={() => changeFilter(filter.value)}
          >
            {filter.label}
          </button>
        ))}
      </div>

      <ErrorAlert message={error} />

      {loading ? (
        <Loader message="Loading vendor applications..." />
      ) : !error && (
        <div className="card shadow-sm">
          <div className="card-body">
            <p className="text-muted">
              Total applications: {pagination?.total_count || 0}
            </p>

            {profiles.length === 0 ? (
              <div className="text-center py-5 text-muted">
                No vendor applications found.
              </div>
            ) : (
              <div className="table-responsive">
                <table className="table align-middle table-hover">
                  <thead>
                    <tr>
                      <th>ID</th>
                      <th>Store Name</th>
                      <th>Applicant</th>
                      <th>Submitted</th>
                      <th>Status</th>
                      <th>Action</th>
                    </tr>
                  </thead>

                  <tbody>
                    {profiles.map((profile) => (
                      <tr key={profile.id}>
                        <td>#{profile.id}</td>

                        <td className="fw-semibold">
                          {profile.store_name}
                        </td>

                        <td>
                          {profile.applicant.first_name}{' '}
                          {profile.applicant.last_name}
                        </td>

                        <td>
                          {new Date(
                            profile.created_at,
                          ).toLocaleDateString()}
                        </td>

                        <td>
                          <StatusBadge
                            status={profile.status}
                          />
                        </td>

                        <td>
                          <Link
                            className="btn btn-sm btn-outline-primary"
                            to={`/admin/vendor-applications/${profile.id}`}
                          >
                            View Details
                          </Link>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}

            {pagination?.total_pages > 1 && (
              <div className="d-flex justify-content-between align-items-center mt-3">
                <button
                  className="btn btn-outline-secondary"
                  disabled={page <= 1}
                  onClick={() => changePage(page - 1)}
                >
                  Previous
                </button>

                <span>
                  Page {page} of {pagination.total_pages}
                </span>

                <button
                  className="btn btn-outline-secondary"
                  disabled={page >= pagination.total_pages}
                  onClick={() => changePage(page + 1)}
                >
                  Next
                </button>
              </div>
            )}
          </div>
        </div>
      )}

      <Link
        to="/admin/dashboard"
        className="btn btn-outline-secondary mt-4"
      >
        Back to Dashboard
      </Link>
    </div>
  )
}