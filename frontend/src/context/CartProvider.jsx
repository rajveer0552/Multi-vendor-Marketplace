import {
  useCallback,
  useEffect,
  useRef,
  useState,
} from 'react'

import CartContext from './CartContext'
import useAuth from '../hooks/useAuth'

import {
  getCart,
  addCartItem,
  updateCartItem,
  removeCartItem,
  clearCart,
} from '../api/cart'

function CustomerCartProvider({ children, customerId }) {
  const [cart, setCart] = useState(null)
  const [loading, setLoading] = useState(Boolean(customerId))
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')

  const busyRef = useRef(false)
  const generationRef = useRef(0)

  const refreshCart = useCallback(async () => {
    if (!customerId || busyRef.current) {
      return
    }

    const generation = ++generationRef.current

    setLoading(true)
    setError('')

    try {
      const response = await getCart()

      if (generation === generationRef.current) {
        setCart(response.cart)
      }
    } catch (error) {
      if (generation === generationRef.current) {
        setError(error.message)
      }
    } finally {
      if (generation === generationRef.current) {
        setLoading(false)
      }
    }
  }, [customerId])

  useEffect(() => {
    let active = true

    if (customerId) {
      const generation = ++generationRef.current

      async function loadCart() {
        try {
          const response = await getCart()

          if (
            active &&
            generation === generationRef.current
          ) {
            setCart(response.cart)
          }
        } catch (error) {
          if (
            active &&
            generation === generationRef.current
          ) {
            setError(error.message)
          }
        } finally {
          if (
            active &&
            generation === generationRef.current
          ) {
            setLoading(false)
          }
        }
      }

      loadCart()
    }

    return () => {
      active = false
      generationRef.current += 1
    }
  }, [customerId])

  async function executeMutation(operation) {
    if (!customerId) {
      throw new Error('Please log in as a customer')
    }

    if (busyRef.current) {
      throw new Error('Another cart update is in progress')
    }

    busyRef.current = true

    const generation = ++generationRef.current

    setBusy(true)
    setLoading(false)
    setError('')

    try {
      const response = await operation()

      if (generation === generationRef.current) {
        setCart(response.cart)
      }

      return response
    } catch (error) {
      if (generation === generationRef.current) {
        setError(error.message)
      }

      throw error
    } finally {
      if (generation === generationRef.current) {
        busyRef.current = false
        setBusy(false)
      }
    }
  }

  function addItem(productId, quantity = 1) {
    return executeMutation(
      () => addCartItem(productId, quantity),
    )
  }

  function updateItem(itemId, quantity) {
    return executeMutation(
      () => updateCartItem(itemId, quantity),
    )
  }

  function removeItem(itemId) {
    return executeMutation(
      () => removeCartItem(itemId),
    )
  }

  function clearItems() {
    return executeMutation(clearCart)
  }

  const value = {
    cart: customerId ? cart : null,
    itemCount: customerId ? cart?.total_quantity || 0 : 0,
    loading,
    busy,
    error,
    refreshCart,
    addItem,
    updateItem,
    removeItem,
    clearItems,
  }

  return (
    <CartContext.Provider value={value}>
      {children}
    </CartContext.Provider>
  )
}

export default function CartProvider({ children }) {
  const { user } = useAuth()

  const customerId = user?.role === 'customer'
    ? user.id
    : null

  return (
    <CustomerCartProvider
      key={customerId ?? 'guest'}
      customerId={customerId}
    >
      {children}
    </CustomerCartProvider>
  )
}