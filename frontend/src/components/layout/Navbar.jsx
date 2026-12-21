import { useState } from 'react'

import {
  Link,
  NavLink,
  useNavigate,
} from 'react-router-dom'

import useAuth from '../../hooks/useAuth'
import { getDashboardRoute } from '../../utils/constants'

import ErrorAlert from '../common/ErrorAlert'
import CartLink from '../cart/CartLink'

export default function Navbar() {
  const { user, loading, logout } = useAuth()
  const navigate = useNavigate()

  const [expanded, setExpanded] = useState(false)
  const [submitting, setSubmitting] = useState(false)
  const [error, setError] = useState('')

  function closeMenu() {
    setExpanded(false)
  }

  async function handleLogout() {
    setSubmitting(true)
    setError('')

    try {
      await logout()

      closeMenu()
      navigate('/login', { replace: true })
    } catch (error) {
      setError(error.message)
    } finally {
      setSubmitting(false)
    }
  }

  function navigationLink(path, label) {
    return (
      <li className="nav-item">
        <NavLink
          className="nav-link"
          to={path}
          end={path === '/'}
          onClick={closeMenu}
        >
          {label}
        </NavLink>
      </li>
    )
  }

  return (
    <>
      <nav className="navbar navbar-expand-lg navbar-dark bg-dark">
        <div className="container">
          <Link
            className="navbar-brand fw-bold"
            to="/"
            onClick={closeMenu}
          >
            Marketplace
          </Link>

          <button
            className="navbar-toggler"
            type="button"
            aria-label="Toggle navigation"
            aria-expanded={expanded}
            aria-controls="main-navigation"
            onClick={() => setExpanded(previous => !previous)}
          >
            <span className="navbar-toggler-icon" />
          </button>

          <div
            id="main-navigation"
            className={`collapse navbar-collapse ${
              expanded ? 'show' : ''
            }`}
          >
            <ul className="navbar-nav me-auto">
              {navigationLink('/', 'Home')}
              {navigationLink('/products', 'Shop')}

              {user?.role === 'customer' && (
                <>
                  {navigationLink(
                    '/customer/become-vendor',
                    'Become a Vendor',
                  )}

                  {navigationLink(
                    '/customer/addresses',
                    'My Addresses',
                  )}

                  {navigationLink(
                    '/customer/orders',
                    'My Orders',
                  )}

                  <li className="nav-item">
                    <CartLink onClick={closeMenu} />
                  </li>
                </>
              )}

              {user?.role === 'vendor' && (
                <>
                  {navigationLink(
                    '/vendor/profile',
                    'Business Profile',
                  )}

                  {navigationLink(
                    '/vendor/products',
                    'Products',
                  )}

                  {navigationLink(
                    '/vendor/inventory',
                    'Inventory',
                  )}

                  {navigationLink(
                    '/vendor/orders',
                    'Orders',
                  )}
                </>
              )}

              {user?.role === 'admin' && (
                <>
                  {navigationLink(
                    '/admin/vendor-applications',
                    'Vendor Applications',
                  )}

                  {navigationLink(
                    '/admin/categories',
                    'Categories',
                  )}

                  {navigationLink(
                    '/admin/products',
                    'Products',
                  )}

                  {navigationLink(
                    '/admin/inventory',
                    'Inventory',
                  )}

                  {navigationLink(
                    '/admin/orders',
                    'Orders',
                  )}
                </>
              )}

              {user && navigationLink(
                getDashboardRoute(user.role),
                'Dashboard',
              )}
            </ul>

            {!loading && (
              <div className="d-flex flex-wrap align-items-center gap-3">
                {user ? (
                  <>
                    <span className="text-light">
                      {user.first_name}

                      <span className="badge text-bg-secondary ms-2">
                        {user.role}
                      </span>
                    </span>

                    <button
                      type="button"
                      className="btn btn-outline-light"
                      onClick={handleLogout}
                      disabled={submitting}
                    >
                      {submitting ? 'Logging out...' : 'Logout'}
                    </button>
                  </>
                ) : (
                  <>
                    <Link
                      to="/login"
                      className="btn btn-outline-light"
                      onClick={closeMenu}
                    >
                      Login
                    </Link>

                    <Link
                      to="/register"
                      className="btn btn-primary"
                      onClick={closeMenu}
                    >
                      Register
                    </Link>
                  </>
                )}
              </div>
            )}
          </div>
        </div>
      </nav>

      {error && (
        <div className="container mt-3">
          <ErrorAlert message={error} />
        </div>
      )}
    </>
  )
}