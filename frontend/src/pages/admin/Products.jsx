import { useEffect, useState } from 'react';

import { getProducts, deactivateProduct } from '../../api/products';
import { formatCurrency } from '../../utils/currency';

import ProductStatusBadge from '../../components/products/ProductStatusBadge';
import Pagination from '../../components/common/Pagination';

export default function Products() {
  const [products, setProducts] = useState([]);
  const [pagination, setPagination] = useState(null);
  const [page, setPage] = useState(1);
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
  }, [page]);

  async function handleDeactivate(product) {
    if (!window.confirm(`Deactivate ${product.name}?`)) {
      return;
    }

    try {
      setBusy(true);
      setError('');
      setMessage('');

      const response = await deactivateProduct(product.id);

      setProducts((previous) =>
        previous.map((item) =>
          item.id === product.id ? response.product : item,
        ),
      );

      setMessage(response.message);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="container py-4">
      <h1>Product Management</h1>

      <p className="text-muted">
        Monitor products across all marketplace vendors.
      </p>

      {error && <div className="alert alert-danger">{error}</div>}
      {message && <div className="alert alert-success">{message}</div>}

      {loading ? (
        <p>Loading products...</p>
      ) : (
        <div className="card shadow-sm">
          <div className="card-body">
            <p>Total products: {pagination?.total_count || 0}</p>

            <div className="table-responsive">
              <table className="table align-middle">
                <thead>
                  <tr>
                    <th>Product</th>
                    <th>SKU</th>
                    <th>Vendor</th>
                    <th>Category</th>
                    <th>Price</th>
                    <th>Status</th>
                    <th>Action</th>
                  </tr>
                </thead>

                <tbody>
                  {products.map((product) => (
                    <tr key={product.id}>
                      <td>{product.name}</td>
                      <td>{product.sku}</td>
                      <td>{product.vendor.store_name}</td>
                      <td>{product.category.name}</td>
                      <td>
                        {formatCurrency(product.price, product.currency)}
                      </td>
                      <td>
                        <ProductStatusBadge status={product.status} />
                      </td>
                      <td>
                        {product.status !== 'inactive' && (
                          <button
                            className="btn btn-sm btn-outline-danger"
                            disabled={busy}
                            onClick={() => handleDeactivate(product)}
                          >
                            Deactivate
                          </button>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {!products.length && (
              <p className="text-muted">No products available.</p>
            )}

            <Pagination
              pagination={pagination}
              onPageChange={(nextPage) => {
                setLoading(true);
                setPage(nextPage);
              }}
            />
          </div>
        </div>
      )}
    </div>
  );
}