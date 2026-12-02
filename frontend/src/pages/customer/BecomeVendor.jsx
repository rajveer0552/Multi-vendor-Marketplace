import { useEffect, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'

import useAuth from '../../hooks/useAuth'
import Loader from '../../components/common/Loader'
import ErrorAlert from '../../components/common/ErrorAlert'
import VendorProfileDetails from '../../components/common/VendorProfileDetails'
import VendorApplicationForm from '../../components/common/VendorApplicationForm'

import {
  getVendorProfile,
  submitVendorApplication,
} from '../../api/vendor'

export default function BecomeVendor() {
  const { refreshUser } = useAuth()
  const navigate = useNavigate()

  const [profile, setProfile] = useState(null)
  const [loading, setLoading] = useState(true)
  const [refreshing, setRefreshing] = useState(false)
  const [error, setError] = useState('')
  const [message, setMessage] = useState('')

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

  async function handleSubmit(values) {
    const response = await submitVendorApplication(values)

    setProfile(response.vendor_profile)
    setMessage(response.message)
  }

  async function handleRefresh() {
    setRefreshing(true)
    setError('')

    try {
      const response = await getVendorProfile()

      setProfile(response.vendor_profile)

      const currentUser = await refreshUser()

      if (!currentUser) {
        navigate('/login', { replace: true })
      } else if (currentUser.role === 'vendor') {
        navigate('/vendor/dashboard', {
          replace: true,
        })
      }
    } catch (error) {
      setError(error.message)
    } finally {
      setRefreshing(false)
    }
  }

  if (loading) {
    return <Loader message="Loading application..." />
  }

  return (
    <div className="container vendor-page py-5">
      <div className="dashboard-banner mb-4">
        <h1>Become a Vendor</h1>

        <p className="mb-0">
          Register your business and start selling
          on our marketplace.
        </p>
      </div>

      <ErrorAlert message={error} />

      {message && (
        <div className="alert alert-success">
          {message}
        </div>
      )}

      {!profile && !error && (
        <VendorApplicationForm
          onSubmit={handleSubmit}
        />
      )}

      {profile?.status === 'pending' && (
        <>
          <div className="alert alert-warning">
            <h5>Application Under Review</h5>

            <p>
              Your application has been submitted.
              Please wait for admin approval.
            </p>

            <button
              className="btn btn-outline-dark"
              onClick={handleRefresh}
              disabled={refreshing}
            >
              {refreshing
                ? 'Checking...'
                : 'Check Application Status'}
            </button>
          </div>

          <VendorProfileDetails profile={profile} />
        </>
      )}

      {profile?.status === 'rejected' && (
        <>
          <VendorProfileDetails profile={profile} />

          <VendorApplicationForm
            key={profile.updated_at}
            profile={profile}
            onSubmit={handleSubmit}
          />
        </>
      )}

      {profile?.status === 'approved' && (
        <div className="alert alert-success">
          <h4>Congratulations!</h4>

          <p>
            Your vendor application has been approved.
          </p>

          <button
            className="btn btn-success"
            onClick={handleRefresh}
            disabled={refreshing}
          >
            Open Vendor Dashboard
          </button>
        </div>
      )}

      <Link
        to="/dashboard"
        className="btn btn-outline-secondary mt-4"
      >
        Back to Dashboard
      </Link>
    </div>
  )
}