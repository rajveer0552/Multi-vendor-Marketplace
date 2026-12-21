import {
  Navigate,
  Route,
  Routes,
} from 'react-router-dom'

import Layout from '../components/layout/Layout'
import ProtectedRoute from './ProtectedRoute'

import Home from '../pages/Home'
import Login from '../pages/auth/Login'
import Register from '../pages/auth/Register'

import CatalogueProducts from '../pages/catalogue/Products'
import CatalogueProductDetails from '../pages/catalogue/ProductDetails'

import CustomerDashboard from '../pages/customer/Dashboard'
import BecomeVendor from '../pages/customer/BecomeVendor'
import Cart from '../pages/customer/Cart'
import Addresses from '../pages/customer/Addresses'
import Checkout from '../pages/customer/Checkout'
import Orders from '../pages/customer/Orders'
import OrderDetail from '../pages/customer/OrderDetail'
import Payment from '../pages/customer/Payment'

import VendorDashboard from '../pages/vendor/Dashboard'
import BusinessProfile from '../pages/vendor/BusinessProfile'
import VendorProducts from '../pages/vendor/Products'
import NewProduct from '../pages/vendor/NewProduct'
import EditProduct from '../pages/vendor/EditProduct'
import VendorInventory from '../pages/vendor/Inventory'
import VendorInventoryDetails from '../pages/vendor/InventoryDetails'
import VendorOrders from '../pages/vendor/Orders'

import AdminDashboard from '../pages/admin/Dashboard'
import VendorApplications from '../pages/admin/VendorApplications'
import VendorApplicationDetails from '../pages/admin/VendorApplicationDetails'
import AdminCategories from '../pages/admin/Categories'
import AdminProducts from '../pages/admin/Products'
import AdminInventory from '../pages/admin/Inventory'
import AdminInventoryDetails from '../pages/admin/InventoryDetails'
import AdminOrders from '../pages/admin/Orders'
import AdminOrderDetail from '../pages/admin/OrderDetail'

import Forbidden from '../pages/Forbidden'
import NotFound from '../pages/NotFound'

import CartProvider from '../context/CartProvider'
import useAuth from '../hooks/useAuth'

import {
  ROLES,
  getDashboardRoute,
} from '../utils/constants'

function DashboardRedirect() {
  const { user } = useAuth()

  return (
    <Navigate
      to={getDashboardRoute(user.role)}
      replace
    />
  )
}

export default function AppRoutes() {
  return (
    <CartProvider>
      <Routes>
        <Route element={<Layout />}>
          {/* Public Routes */}

          <Route path="/" element={<Home />} />
          <Route path="/login" element={<Login />} />
          <Route path="/register" element={<Register />} />
          <Route path="/forbidden" element={<Forbidden />} />

          <Route
            path="/products"
            element={<CatalogueProducts />}
          />

          <Route
            path="/products/:id"
            element={<CatalogueProductDetails />}
          />

          {/* Authenticated Routes */}

          <Route element={<ProtectedRoute />}>
            <Route
              path="/dashboard"
              element={<DashboardRedirect />}
            />
          </Route>

          {/* Customer Routes */}

          <Route
            element={
              <ProtectedRoute allowedRoles={[ROLES.CUSTOMER]} />
            }
          >
            <Route
              path="/customer/dashboard"
              element={<CustomerDashboard />}
            />

            <Route
              path="/customer/become-vendor"
              element={<BecomeVendor />}
            />

            <Route
              path="/customer/cart"
              element={<Cart />}
            />

            <Route
              path="/customer/addresses"
              element={<Addresses />}
            />

            <Route
              path="/customer/checkout"
              element={<Checkout />}
            />

            <Route
              path="/customer/orders"
              element={<Orders />}
            />

            <Route
              path="/customer/orders/:id"
              element={<OrderDetail />}
            />

            <Route
              path="/customer/orders/:orderId/payment"
              element={<Payment />}
            />
          </Route>

          {/* Vendor Routes */}

          <Route
            element={
              <ProtectedRoute allowedRoles={[ROLES.VENDOR]} />
            }
          >
            <Route
              path="/vendor/dashboard"
              element={<VendorDashboard />}
            />

            <Route
              path="/vendor/profile"
              element={<BusinessProfile />}
            />

            <Route
              path="/vendor/products"
              element={<VendorProducts />}
            />

            <Route
              path="/vendor/products/new"
              element={<NewProduct />}
            />

            <Route
              path="/vendor/products/:id/edit"
              element={<EditProduct />}
            />

            <Route
              path="/vendor/inventory"
              element={<VendorInventory />}
            />

            <Route
              path="/vendor/inventory/:id"
              element={<VendorInventoryDetails />}
            />

            <Route
              path="/vendor/orders"
              element={<VendorOrders />}
            />
          </Route>

          {/* Admin Routes */}

          <Route
            element={
              <ProtectedRoute allowedRoles={[ROLES.ADMIN]} />
            }
          >
            <Route
              path="/admin/dashboard"
              element={<AdminDashboard />}
            />

            <Route
              path="/admin/vendor-applications"
              element={<VendorApplications />}
            />

            <Route
              path="/admin/vendor-applications/:id"
              element={<VendorApplicationDetails />}
            />

            <Route
              path="/admin/categories"
              element={<AdminCategories />}
            />

            <Route
              path="/admin/products"
              element={<AdminProducts />}
            />

            <Route
              path="/admin/inventory"
              element={<AdminInventory />}
            />

            <Route
              path="/admin/inventory/:id"
              element={<AdminInventoryDetails />}
            />

            <Route
              path="/admin/orders"
              element={<AdminOrders />}
            />

            <Route
              path="/admin/orders/:id"
              element={<AdminOrderDetail />}
            />
          </Route>

          <Route path="*" element={<NotFound />} />
        </Route>
      </Routes>
    </CartProvider>
  )
}