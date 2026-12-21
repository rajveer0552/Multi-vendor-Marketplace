const STATUS_COLORS = {
  pending_payment: 'warning',
  confirmed: 'info',
  processing: 'primary',
  partially_shipped: 'primary',
  shipped: 'primary',
  delivered: 'success',
  cancelled: 'danger',
  expired: 'secondary',
}

export default function OrderStatusBadge({ status }) {
  const color = STATUS_COLORS[status] || 'secondary'
  const label = status?.replace(/_/g, ' ') || 'unknown'

  return (
    <span className={`badge text-bg-${color} text-capitalize`}>
      {label}
    </span>
  )
}
