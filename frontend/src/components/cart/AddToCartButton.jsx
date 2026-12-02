import { useState } from 'react'

import {
  useLocation,
  useNavigate,
} from 'react-router-dom'

import useAuth from '../../hooks/useAuth'
import useCart from '../../hooks/useCart'

export default function AddToCartButton({
  product,
  quantity = 1,
  className = 'btn btn-primary',
}) {
  const { user, loading } = useAuth()
  const { addItem, busy } = useCart()

  const navigate = useNavigate()
  const location = useLocation()

  const [message, setMessage] = useState('')
  const [error, setError] = useState('')

  const outOfStock = product.availability === 'out_of_stock'

  if (user && user.role !== 'customer') {
    return null
  }

  async function handleAddToCart() {
    setError('')
    setMessage('')

    if (!user) {
      navigate('/login', {
        state: {
          from: location,
        },
      })

      return
    }

    try {
      await addItem(product.id, quantity)
      setMessage('Added to cart successfully')
    } catch (error) {
      setError(error.message)
    }
  }

  return (
    <div className="d-grid gap-2">
      <button
        type="button"
        className={className}
        onClick={handleAddToCart}
        disabled={loading || busy || outOfStock}
      >
        {outOfStock ? 'Out of Stock' : 'Add to Cart'}
      </button>

      {message && (
        <div className="text-success small" role="status">
          {message}
        </div>
      )}

      {error && (
        <div className="text-danger small" role="alert">
          {error}
        </div>
      )}
    </div>
  )
}