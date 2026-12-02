import { useEffect, useState } from 'react';

import {
  getAllCategories,
  createCategory,
  updateCategory,
} from '../../api/categories';

const initialValues = {
  name: '',
  description: '',
  active: true,
};

export default function Categories() {
  const [categories, setCategories] = useState([]);
  const [values, setValues] = useState(initialValues);
  const [editingId, setEditingId] = useState(null);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');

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

  function resetForm() {
    setEditingId(null);
    setValues(initialValues);
  }

  function handleEdit(category) {
    setEditingId(category.id);

    setValues({
      name: category.name,
      description: category.description || '',
      active: category.active,
    });

    setError('');
    setMessage('');
  }

  async function handleSubmit(event) {
    event.preventDefault();

    setError('');
    setMessage('');

    if (!values.name.trim() || values.name.trim().length > 100) {
      setError('Category name must contain between 1 and 100 characters');
      return;
    }

    if (values.description.length > 1000) {
      setError('Description cannot exceed 1000 characters');
      return;
    }

    try {
      setBusy(true);

      const attributes = {
        ...values,
        name: values.name.trim(),
        description: values.description.trim(),
      };

      const response = editingId
        ? await updateCategory(editingId, attributes)
        : await createCategory(attributes);

      setCategories(await getAllCategories());
      setMessage(response.message);
      resetForm();
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
    }
  }

  async function toggleCategory(category) {
    try {
      setBusy(true);
      setError('');
      setMessage('');

      const response = await updateCategory(category.id, {
        active: !category.active,
      });

      setCategories(await getAllCategories());
      setMessage(response.message);
      resetForm();
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
    }
  }

  if (loading) {
    return <div className="container py-5">Loading categories...</div>;
  }

  return (
    <div className="container py-4">
      <h1>Category Management</h1>
      <p className="text-muted">
        Create and manage marketplace product categories.
      </p>

      {error && <div className="alert alert-danger">{error}</div>}
      {message && <div className="alert alert-success">{message}</div>}

      <div className="row g-4">
        <div className="col-lg-4">
          <div className="card shadow-sm">
            <div className="card-body">
              <h4>{editingId ? 'Edit Category' : 'Create Category'}</h4>

              <form onSubmit={handleSubmit}>
                <div className="mb-3">
                  <label htmlFor="category-name" className="form-label">
                    Category Name
                  </label>

                  <input
                    id="category-name"
                    className="form-control"
                    value={values.name}
                    maxLength={100}
                    onChange={(event) =>
                      setValues({ ...values, name: event.target.value })
                    }
                    disabled={busy}
                    required
                  />
                </div>

                <div className="mb-3">
                  <label htmlFor="category-description" className="form-label">
                    Description
                  </label>

                  <textarea
                    id="category-description"
                    className="form-control"
                    rows="4"
                    maxLength={1000}
                    value={values.description}
                    onChange={(event) =>
                      setValues({ ...values, description: event.target.value })
                    }
                    disabled={busy}
                  />
                </div>

                <div className="form-check mb-3">
                  <input
                    id="category-active"
                    type="checkbox"
                    className="form-check-input"
                    checked={values.active}
                    onChange={(event) =>
                      setValues({ ...values, active: event.target.checked })
                    }
                    disabled={busy}
                  />

                  <label htmlFor="category-active" className="form-check-label">
                    Active
                  </label>
                </div>

                <button className="btn btn-primary" disabled={busy}>
                  {busy ? 'Saving...' : 'Save Category'}
                </button>

                {editingId && (
                  <button
                    type="button"
                    className="btn btn-outline-secondary ms-2"
                    onClick={resetForm}
                    disabled={busy}
                  >
                    Cancel
                  </button>
                )}
              </form>
            </div>
          </div>
        </div>

        <div className="col-lg-8">
          <div className="card shadow-sm">
            <div className="card-body">
              <h4>Categories ({categories.length})</h4>

              <div className="table-responsive">
                <table className="table align-middle">
                  <thead>
                    <tr>
                      <th>Name</th>
                      <th>Status</th>
                      <th>Actions</th>
                    </tr>
                  </thead>

                  <tbody>
                    {categories.map((category) => (
                      <tr key={category.id}>
                        <td>{category.name}</td>

                        <td>
                          <span className={`badge ${
                            category.active
                              ? 'text-bg-success'
                              : 'text-bg-secondary'
                          }`}>
                            {category.active ? 'Active' : 'Inactive'}
                          </span>
                        </td>

                        <td>
                          <div className="d-flex gap-2 flex-wrap">
                            <button
                              className="btn btn-sm btn-outline-primary"
                              onClick={() => handleEdit(category)}
                              disabled={busy}
                            >
                              Edit
                            </button>

                            <button
                              className="btn btn-sm btn-outline-secondary"
                              onClick={() => toggleCategory(category)}
                              disabled={busy}
                            >
                              {category.active ? 'Deactivate' : 'Activate'}
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              {!categories.length && (
                <p className="text-muted">No categories available.</p>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}