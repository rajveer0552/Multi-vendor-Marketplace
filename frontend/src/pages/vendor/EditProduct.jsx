import { useEffect, useState } from 'react';
import { Link, useLocation, useParams } from 'react-router-dom';

import { getAllCategories } from '../../api/categories';
import { getProduct, updateProduct } from '../../api/products';

import ProductForm from '../../components/products/ProductForm';
import ProductImages from '../../components/products/ProductImages';

export default function EditProduct() {
  const { id } = useParams();
  const location = useLocation();

  const [product, setProduct] = useState(null);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [message, setMessage] = useState(location.state?.message || '');

  useEffect(() => {
    let active = true;

    Promise.all([
      getProduct(id),
      getAllCategories(),
    ])
      .then(([productResponse, categoryResponse]) => {
        if (!active) return;

        const currentProduct = productResponse.product;
        const availableCategories = [...categoryResponse];

        if (!availableCategories.some(
          (category) => category.id === currentProduct.category_id,
        )) {
          availableCategories.push(currentProduct.category);
        }

        setProduct(currentProduct);
        setCategories(availableCategories);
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
  }, [id]);

  async function handleSubmit(attributes) {
    const response = await updateProduct(id, attributes);

    setProduct(response.product);
    setMessage(response.message);
  }

  if (loading) {
    return <div className="container py-5">Loading product...</div>;
  }

  return (
    <div className="container py-4 product-form-page">
      <Link to="/vendor/products" className="btn btn-outline-secondary mb-3">
        Back to Products
      </Link>

      <h1>Edit Product</h1>

      {error && <div className="alert alert-danger">{error}</div>}
      {message && <div className="alert alert-success">{message}</div>}

      {product && (
        <>
          <div className="card shadow-sm">
            <div className="card-body">
              <ProductForm
                key={product.id}
                product={product}
                categories={categories}
                onSubmit={handleSubmit}
              />
            </div>
          </div>

          <ProductImages
            product={product}
            onUpdate={setProduct}
          />
        </>
      )}
    </div>
  );
}