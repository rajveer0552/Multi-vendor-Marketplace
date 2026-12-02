import { useState } from 'react';

import {
  uploadProductImages,
  deleteProductImage,
} from '../../api/products';

import { validateImages } from '../../utils/productValidators';

export default function ProductImages({ product, onUpdate }) {
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');
  const [busy, setBusy] = useState(false);

  const images = product.images || [];

  async function handleUpload(event) {
    const input = event.target;
    const files = Array.from(input.files || []);

    if (!files.length) {
      return;
    }

    const validationError = validateImages(files, images.length);

    setError(validationError);
    setMessage('');

    if (validationError) {
      input.value = '';
      return;
    }

    try {
      setBusy(true);

      const response = await uploadProductImages(product.id, files);

      onUpdate(response.product);
      setMessage(response.message);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
      input.value = '';
    }
  }

  async function handleDelete(imageId) {
    if (!window.confirm('Delete this product image?')) {
      return;
    }

    try {
      setBusy(true);
      setError('');
      setMessage('');

      const response = await deleteProductImage(product.id, imageId);

      onUpdate(response.product);
      setMessage(response.message);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
    }
  }

  return (
    <section className="card shadow-sm mt-4">
      <div className="card-body">
        <h4>Product Images</h4>

        <p className="text-muted">
          Upload up to 5 images. JPEG, PNG or WebP, maximum 5 MB each.
        </p>

        {error && (
          <div className="alert alert-danger" role="alert">
            {error}
          </div>
        )}

        {message && (
          <div className="alert alert-success" role="status">
            {message}
          </div>
        )}

        <div className="row g-3 mb-3">
          {images.map((image) => (
            <div key={image.id} className="col-6 col-md-4">
              <img
                src={image.url}
                alt={image.filename}
                className="product-image rounded border"
              />

              <button
                type="button"
                className="btn btn-sm btn-outline-danger mt-2"
                disabled={busy}
                onClick={() => handleDelete(image.id)}
              >
                Delete Image
              </button>
            </div>
          ))}
        </div>

        <label htmlFor="product-images" className="form-label">
          Upload Images
        </label>

        <input
          id="product-images"
          type="file"
          className="form-control"
          multiple
          accept="image/jpeg,image/png,image/webp"
          disabled={busy || images.length >= 5}
          onChange={handleUpload}
        />

        <small className="text-muted">
          {images.length}/5 images uploaded
        </small>
      </div>
    </section>
  );
}