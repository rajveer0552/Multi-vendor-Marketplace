const STATUS_CONFIG = {
  in_stock: {
    label: 'In Stock',
    className: 'text-bg-success',
  },
  low_stock: {
    label: 'Low Stock',
    className: 'text-bg-warning',
  },
  out_of_stock: {
    label: 'Out of Stock',
    className: 'text-bg-danger',
  },
}

export default function StockStatusBadge({ status }) {
  const config = STATUS_CONFIG[status] || {
    label: 'Unknown',
    className: 'text-bg-secondary',
  }

  return (
    <span className={`badge ${config.className}`}>
      {config.label}
    </span>
  )
}