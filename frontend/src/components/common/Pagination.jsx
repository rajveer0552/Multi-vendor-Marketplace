export default function Pagination({ pagination, onPageChange }) {
  if (!pagination || pagination.total_pages <= 1) {
    return null;
  }

  const { page, total_pages: totalPages } = pagination;

  return (
    <nav aria-label="Pagination" className="mt-4">
      <div className="d-flex justify-content-center align-items-center gap-3">
        <button
          type="button"
          className="btn btn-outline-primary"
          disabled={page <= 1}
          onClick={() => onPageChange(page - 1)}
        >
          Previous
        </button>

        <span>
          Page {page} of {totalPages}
        </span>

        <button
          type="button"
          className="btn btn-outline-primary"
          disabled={page >= totalPages}
          onClick={() => onPageChange(page + 1)}
        >
          Next
        </button>
      </div>
    </nav>
  );
}