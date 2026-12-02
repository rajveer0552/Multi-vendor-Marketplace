import { NavLink } from 'react-router-dom'

import useAuth from '../../hooks/useAuth'
import useCart from '../../hooks/useCart'

export default function CartLink({ onClick }) {
  const { user } = useAuth()
  const { itemCount } = useCart()

  if (user?.role !== 'customer') {
    return null
  }

  return (
    <NavLink
      to="/customer/cart"
      className="nav-link d-flex align-items-center gap-2"
      onClick={onClick}
    >
      <svg
        xmlns="http://www.w3.org/2000/svg"
        width="20"
        height="20"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
      >
        <circle cx="9" cy="21" r="1" />
        <circle cx="20" cy="21" r="1" />

        <path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6" />
      </svg>

      Cart

      <span className="badge rounded-pill text-bg-primary">
        {itemCount}
      </span>
    </NavLink>
  )
}