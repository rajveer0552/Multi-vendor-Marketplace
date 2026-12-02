import { useState } from 'react';

import {
  initialProductValues,
  validateProduct,
  sanitizeProduct,
  PRODUCT_STATUSES,
} from '../../utils/productValidators';

export default function ProductForm({
  product,
  categories,
  onSubmit,
}) {
  const [values, setValues] = useState({
    ...initialProductValues,
    ...product,
    category_id: product?.category_id || '',
  });

  const [errors, setErrors] = useState({});
  const [serverError, setServerError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  function handleChange(event) {
    const { name, value } = event.target;

    setValues((previous) => ({
      ...previous,
      [name]: value,
    }));

    setErrors((previous) => ({
      ...previous,
      [name]: '',
    }));
  }

  async function handleSubmit(event) {
    event.preventDefault();

    const validationErrors = validateProduct(values);

    setErrors(validationErrors);
    setServerError('');

    if (Object.keys(validationErrors).length) {
      return;
    }

    try {
      setSubmitting(true);
      await onSubmit(sanitizeProduct(values));
    } catch (error) {
      setServerError(error.message);
    } finally {
      setSubmitting(false);
    }
  }

  function renderInput(name, label, type = 'text') {
    return (
      <div className="mb-3">
        <label htmlFor={name} className="form-label">
          {label}
        </label>

        <input
          id={name}
          name={name}
          type={type}
          step={type === 'number' ? '0.01' : undefined}
          className={`form-control ${errors[name] ? 'is-invalid' : ''}`}
          value={values[name]}
          onChange={handleChange}
          disabled={submitting}
        />

        <div className="invalid-feedback">
          {errors[name]}
        </div>
      </div>
    );
  }

  return (
    <form onSubmit={handleSubmit} noValidate>
      {serverError && (
        <div className="alert alert-danger" role="alert">
          {serverError}
        </div>
      )}

      {renderInput('name', 'Product Name')}
      {renderInput('sku', 'SKU')}
      {renderInput('price', 'Price (INR)', 'number')}

      <div className="mb-3">
        <label htmlFor="category_id" className="form-label">
          Category
        </label>

        <select
          id="category_id"
          name="category_id"
          className={`form-select ${errors.category_id ? 'is-invalid' : ''}`}
          value={values.category_id}
          onChange={handleChange}
          disabled={submitting}
        >
          <option value="">Select category</option>

          {categories.map((category) => (
            <option
              key={category.id}
              value={category.id}
              disabled={!category.active}
            >
              {category.name}
              {!category.active ? ' (Inactive)' : ''}
            </option>
          ))}
        </select>

        <div className="invalid-feedback">
          {errors.category_id}
        </div>
      </div>

      <div className="mb-3">
        <label htmlFor="description" className="form-label">
          Description
        </label>

        <textarea
          id="description"
          name="description"
          rows="5"
          className={`form-control ${errors.description ? 'is-invalid' : ''}`}
          value={values.description}
          onChange={handleChange}
          disabled={submitting}
        />

        <div className="invalid-feedback">
          {errors.description}
        </div>
      </div>

      <div className="mb-3">
        <label htmlFor="status" className="form-label">
          Status
        </label>

        <select
          id="status"
          name="status"
          className="form-select"
          value={values.status}
          onChange={handleChange}
          disabled={submitting}
        >
          {PRODUCT_STATUSES.map((status) => (
            <option key={status} value={status}>
              {status}
            </option>
          ))}
        </select>
      </div>

      <button
        type="submit"
        className="btn btn-primary"
        disabled={submitting}
      >
        {submitting ? 'Saving...' : 'Save Product'}
      </button>
    </form>
  );
}