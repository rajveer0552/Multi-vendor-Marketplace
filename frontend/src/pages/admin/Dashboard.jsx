import DashboardContent from '../../components/common/DashboardContent'
import { getAdminDashboard } from '../../api/dashboard'

const features = [
  {
    title: 'Vendor Approvals',
    description: 'Review and approve vendor applications.',
    path: '/admin/vendor-applications',
    action: 'Manage Applications',
  },
  {
    title: 'Manage Users',
    description: 'Manage marketplace user accounts.',
  },
  {
    title: 'Category Management',
    description: 'Create and manage marketplace categories.',
    path: '/admin/categories',
    action: 'Manage Categories',
  },
  {
    title: 'Product Management',
    description: 'Monitor marketplace product listings.',
    path: '/admin/products',
    action: 'Manage Products',
  },
  {
    title: 'Inventory Monitoring',
    description: 'Monitor stock availability across all vendors.',
    path: '/admin/inventory',
    action: 'View Inventory',
  },
  {
    title: 'Order Management',
    description: 'Monitor marketplace orders.',
    path: '/admin/orders',
    action: 'View Orders',
  },
  {
    title: 'Commission Management',
    description: 'Manage marketplace commission settings.',
  },
  {
    title: 'Reports and Analytics',
    description: 'Monitor overall marketplace performance.',
  },
]

export default function AdminDashboard() {
  return (
    <DashboardContent
      title="Admin Dashboard"
      description="Manage and monitor the marketplace."
      loadDashboard={getAdminDashboard}
      features={features}
    />
  )
}