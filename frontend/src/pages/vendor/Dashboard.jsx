import DashboardContent from '../../components/common/DashboardContent'
import { getVendorDashboard } from '../../api/dashboard'

const features = [
  {
    title: 'Business Profile',
    description: 'View your registered business details.',
    path: '/vendor/profile',
    action: 'View Profile',
  },
  {
    title: 'Manage Products',
    description: 'Create, update and manage your products.',
    path: '/vendor/products',
    action: 'Manage Products',
  },
  {
    title: 'Inventory',
    description: 'Monitor stock and product availability.',
    path: '/vendor/inventory',
    action: 'Manage Inventory',
  },
  {
    title: 'Vendor Orders',
    description: 'Manage customer orders and fulfilment.',
    path: '/vendor/orders',
    action: 'Manage Orders',
  },
  {
    title: 'Sales Analytics',
    description: 'Track revenue and product performance.',
  },
  {
    title: 'Payments',
    description: 'Monitor commissions and payouts.',
  },
]

export default function VendorDashboard() {
  return (
    <DashboardContent
      title="Vendor Dashboard"
      description="Manage your products, inventory and sales."
      loadDashboard={getVendorDashboard}
      features={features}
    />
  )
}