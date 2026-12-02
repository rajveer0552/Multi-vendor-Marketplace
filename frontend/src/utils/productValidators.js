export const initialProductValues = {
  name: '',
  sku: '',
  description: '',
  price: '',
  category_id: '',
  status: 'draft',
};

export const PRODUCT_STATUSES = [
  'draft',
  'active',
  'inactive',
];

export function validateProduct(values) {
  const errors = {};

  if (!values.name.trim()) {
    errors.name = 'Product name is required';
  } else if (values.name.trim().length > 150) {
    errors.name = 'Product name cannot exceed 150 characters';
  }

  if (!values.sku.trim()) {
    errors.sku = 'SKU is required';
  } else if (
    values.sku.trim().length > 50 ||
    !/^[a-zA-Z0-9_-]+$/.test(values.sku.trim())
  ) {
    errors.sku = 'Enter a valid SKU';
  }

  if (!values.description.trim()) {
    errors.description = 'Description is required';
  } else if (values.description.trim().length > 5000) {
    errors.description = 'Description cannot exceed 5000 characters';
  }

  const price = Number(values.price);

  if (
    !/^\d+(\.\d{1,2})?$/.test(String(values.price)) ||
    !Number.isFinite(price) ||
    price <= 0 ||
    price > 9999999999.99
  ) {
    errors.price = 'Enter a valid positive price with up to two decimal places';
  }

  if (!values.category_id) {
    errors.category_id = 'Category is required';
  }

  if (!PRODUCT_STATUSES.includes(values.status)) {
    errors.status = 'Invalid product status';
  }

  return errors;
}

export function sanitizeProduct(values) {
  return {
    name: values.name.trim(),
    sku: values.sku.trim().toUpperCase(),
    description: values.description.trim(),
    price: String(values.price),
    category_id: Number(values.category_id),
    status: values.status,
  };
}

export function validateImages(files, existingCount = 0) {
  const allowedTypes = [
    'image/jpeg',
    'image/png',
    'image/webp',
  ];

  if (existingCount + files.length > 5) {
    return 'A product can have a maximum of 5 images';
  }

  for (const file of files) {
    if (!allowedTypes.includes(file.type)) {
      return 'Only JPEG, PNG and WebP images are supported';
    }

    if (file.size > 5 * 1024 * 1024) {
      return 'Each image must be 5 MB or smaller';
    }
  }

  return '';
}