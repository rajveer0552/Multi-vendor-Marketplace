import { useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'

import {
  getVendorApplication,
  approveVendorApplication,
  rejectVendorApplication,
} from '../../api/admin'

import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import VendorProfileDetails from '../../components/common/VendorProfileDetails'

export default function VendorApplicationDetails() {
  const { id } = useParams()

  const [profile, setProfile] = useState(null)
  const [loading, setLoading] = useState(true)
  const [submitting, setSubmitting] = useState(false)
  const [error, setError] = useState('')
  const [message, setMessage] = useState('')
  const [action, setAction] = useState('')
  const [reason, setReason] = useState('')

  useEffect(() => {
    let active = true

    async function loadApplication() {
      try {
        const response = await getVendorApplication(id)

        if (active) {
          setProfile(response.vendor_profile)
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

    loadApplication()

    return () => {
      active = false
    }
  }, [id])

  async function handleReview() {
    setError('')
    setMessage('')

    if (action === 'reject' && !reason.trim()) {
      setError('Rejection reason is required')
      return
    }

    setSubmitting(true)

    try {
      const response =
        action === 'approve'
          ? await approveVendorApplication(id)
          : await rejectVendorApplication(
              id,
              reason.trim(),
            )

      setProfile(response.vendor_profile)
      setMessage(response.message)
      setAction('')
      setReason('')
    } catch (error) {
      setError(error.message)
    } finally {
      setSubmitting(false)
    }
  }

  if (loading) {
    return <Loader message="Loading application..." />
  }

  if (!profile) {
    return (
      <div className="container py-5">
        <ErrorAlert message={error} />

        <Link to="/admin/vendor-applications">
          Back to Applications
        </Link>
      </div>
    )
  }

  return (
    <div className="container vendor-page py-5">
      <div className="dashboard-banner mb-4">
        <h1>Application #{profile.id}</h1>

        <p className="mb-0">
          Review business registration details.
        </p>
      </div>

      <ErrorAlert message={error} />

      {message && (
        <div className="alert alert-success">
          {message}
        </div>
      )}

      <div className="card shadow-sm mb-4">
        <div className="card-body">
          <h4>Applicant Information</h4>

          <p className="mb-1">
            <strong>Name:</strong>{' '}
            {profile.applicant.first_name}{' '}
            {profile.applicant.last_name}
          </p>

          <p className="mb-1">
            <strong>Email:</strong>{' '}
            {profile.applicant.email}
          </p>

          <p className="mb-0">
            <strong>Role:</strong>{' '}
            {profile.applicant.role}
          </p>
        </div>
      </div>

      <VendorProfileDetails profile={profile} />

      {profile.status === 'pending' && (
        <div className="card shadow-sm">
          <div className="card-body p-4">
            <h4>Review Application</h4>

            {!action && (
              <div className="d-flex flex-wrap gap-3">
                <button
                  className="btn btn-success"
                  onClick={() => setAction('approve')}
                >
                  Approve Application
                </button>

                <button
                  className="btn btn-outline-danger"
                  onClick={() => setAction('reject')}
                >
                  Reject Application
                </button>
              </div>
            )}

            {action === 'approve' && (
              <div className="alert alert-warning mt-3">
                Approving this application will grant
                the applicant the vendor role.
                Confirm that you have reviewed the
                business details.
              </div>
            )}

            {action === 'reject' && (
              <div className="mt-3">
                <label
                  htmlFor="rejection_reason"
                  className="form-label"
                >
                  Rejection Reason
                </label>

                <textarea
                  id="rejection_reason"
                  className="form-control"
                  rows={4}
                  maxLength={1000}
                  value={reason}
                  disabled={submitting}
                  onChange={(event) =>
                    setReason(event.target.value)
                  }
                  placeholder="Explain why the application is rejected"
                />
              </div>
            )}

            {action && (
              <div className="d-flex gap-3 mt-3">
                <button
                  className={`btn ${
                    action === 'approve'
                      ? 'btn-success'
                      : 'btn-danger'
                  }`}
                  disabled={submitting}
                  onClick={handleReview}
                >
                  {submitting
                    ? 'Processing...'
                    : action === 'approve'
                      ? 'Confirm Approval'
                      : 'Confirm Rejection'}
                </button>

                <button
                  className="btn btn-outline-secondary"
                  disabled={submitting}
                  onClick={() => {
                    setAction('')
                    setReason('')
                    setError('')
                  }}
                >
                  Cancel
                </button>
              </div>
            )}
          </div>
        </div>
      )}

      <Link
        to="/admin/vendor-applications"
        className="btn btn-outline-secondary mt-4"
      >
        Back to Applications
      </Link>
    </div>
  )
}