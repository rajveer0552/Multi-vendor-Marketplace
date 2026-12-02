import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';

import { getProducts, deleteProduct } from '../../api/products';
import { formatCurrency } from '../../utils/currency';

import ProductStatusBadge from '../../components/products/ProductStatusBadge';
import Pagination from '../../components/common/Pagination';

export default function Products() {
  const [products, setProducts] = useState([]);
  const [pagination, setPagination] = useState(null);
  const [page, setPage] = useState(1);
  const [revision, setRevision] = useState(0);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');

  useEffect(() => {
    let active = true;

    getProducts(page)
      .then((response) => {
        if (!active) return;

        setProducts(response.products);
        setPagination(response.pagination);
        setError('');
      })
      .catch((requestError) => {
        if (active) setError(requestError.message);
      })
      .finally(() => {
        if (active) setLoading(false);
      });

    return () => {
      active = false;
    };
  }, [page, revision]);

  async function handleDelete(product) {
    if (!window.confirm(`Delete ${product.name}?`)) {
      return;
    }

    try {
      setBusy(true);
      setError('');
      setMessage('');

      const response = await deleteProduct(product.id);

      setMessage(response.message);
      setLoading(true);

      if (products.length === 1 && page > 1) {
        setPage(page - 1);
      } else {
        setRevision((previous) => previous + 1);
      }
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
    }
  }

  function handlePageChange(nextPage) {
    setLoading(true);
    setPage(nextPage);
  }

  return (
    <div className="container py-4">
      <div className="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
        <div>
          <h1>Manage Products</h1>
          <p className="text-muted mb-0">
            Create and manage your store products.
          </p>
        </div>

        <Link to="/vendor/products/new" className="btn btn-primary">
          Add Product
        </Link>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}
      {message && <div className="alert alert-success">{message}</div>}

      {loading ? (
        <p>Loading products...</p>
      ) : (
        <>
          <div className="row g-4">
            {products.map((product) => (
              <div key={product.id} className="col-md-6 col-lg-4">
                <div className="card shadow-sm h-100">
                  {product.images?.length ? (
                    <img
                      src={product.images[0].url}
                      alt={product.name}
                      className="card-img-top product-card-image"
                    />
                  ) : (
                    <div className="product-image-placeholder">
                      No Image
                    </div>
                  )}

                  <div className="card-body">
                    <div className="d-flex justify-content-between gap-2">
                      <h5>{product.name}</h5>
                      <ProductStatusBadge status={product.status} />
                    </div>

                    <p className="text-muted mb-1">
                      SKU: {product.sku}
                    </p>

                    <p className="text-muted">
                      {product.category.name}
                    </p>

                    <h5>
                      {formatCurrency(product.price, product.currency)}
                    </h5>

                    <div className="d-flex gap-2 mt-3">
                      <Link
                        to={`/vendor/products/${product.id}/edit`}
                        className="btn btn-outline-primary"
                      >
                        Edit
                      </Link>

                      {product.status === 'draft' && (
                        <button
                          className="btn btn-outline-danger"
                          disabled={busy}
                          onClick={() => handleDelete(product)}
                        >
                          Delete
                        </button>
                      )}
                    </div>
                  </div>
                </div>
              </div>
            ))}
          </div>

          {!products.length && !error && (
            <div className="alert alert-info">
              You have not added any products yet.
            </div>
          )}

          <Pagination
            pagination={pagination}
            onPageChange={handlePageChange}
          />
        </>
      )}
    </div>
  );
}