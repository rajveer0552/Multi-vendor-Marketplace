import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'

import { getVendorProfile } from '../../api/vendor'
import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import VendorProfileDetails from '../../components/common/VendorProfileDetails'

export default function BusinessProfile() {
  const [profile, setProfile] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function loadProfile() {
      try {
        const response = await getVendorProfile()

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

    loadProfile()

    return () => {
      active = false
    }
  }, [])

  if (loading) {
    return <Loader message="Loading business profile..." />
  }

  return (
    <div className="container vendor-page py-5">
      <div className="dashboard-banner mb-4">
        <h1>Business Profile</h1>

        <p className="mb-0">
          View your registered business information.
        </p>
      </div>

      <ErrorAlert message={error} />

      {profile ? (
        <VendorProfileDetails profile={profile} />
      ) : !error && (
        <div className="alert alert-warning">
          No business profile is associated with this
          vendor account. Contact an administrator.
        </div>
      )}

      <Link
        to="/vendor/dashboard"
        className="btn btn-outline-secondary"
      >
        Back to Dashboard
      </Link>
    </div>
  )
}