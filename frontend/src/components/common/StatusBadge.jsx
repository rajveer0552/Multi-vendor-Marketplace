const statusClasses = {
  pending: 'text-bg-warning',
  approved: 'text-bg-success',
  rejected: 'text-bg-danger',
}

export default function StatusBadge({ status }) {
  const statusClass =
    statusClasses[status] || 'text-bg-secondary'

  return (
    <span className={`badge text-capitalize ${statusClass}`}>
      {status || 'Unknown'}
    </span>
  )
}