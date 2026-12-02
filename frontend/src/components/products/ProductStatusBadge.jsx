const statusClasses = {
  draft: 'text-bg-secondary',
  active: 'text-bg-success',
  inactive: 'text-bg-danger',
};

export default function ProductStatusBadge({ status }) {
  return (
    <span
      className={`badge ${statusClasses[status] || 'text-bg-secondary'}`}
    >
      {status || 'Unknown'}
    </span>
  );
}