import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';

import { getAllCategories } from '../../api/categories';
import { createProduct } from '../../api/products';

import ProductForm from '../../components/products/ProductForm';

export default function NewProduct() {
  const navigate = useNavigate();

  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    let active = true;

    getAllCategories()
      .then((data) => {
        if (active) setCategories(data);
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
  }, []);

  async function handleSubmit(attributes) {
    const response = await createProduct(attributes);

    navigate(`/vendor/products/${response.product.id}/edit`, {
      state: { message: response.message },
    });
  }

  return (
    <div className="container py-4 product-form-page">
      <Link to="/vendor/products" className="btn btn-outline-secondary mb-3">
        Back to Products
      </Link>

      <h1>Create Product</h1>

      <p className="text-muted">
        Enter product details. Images can be uploaded after saving.
      </p>

      {error && <div className="alert alert-danger">{error}</div>}

      {loading ? (
        <p>Loading categories...</p>
      ) : categories.length ? (
        <div className="card shadow-sm">
          <div className="card-body">
            <ProductForm
              categories={categories}
              onSubmit={handleSubmit}
            />
          </div>
        </div>
      ) : !error && (
        <div className="alert alert-warning">
          No active categories are available. Contact the marketplace admin.
        </div>
      )}
    </div>
  );
}