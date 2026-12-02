import { apiRequest } from './client';

export function getProducts(page = 1) {
  return apiRequest(`/products?page=${page}`);
}

export function getProduct(id) {
  return apiRequest(`/products/${id}`);
}

export function createProduct(product) {
  return apiRequest('/products', {
    method: 'POST',
    body: JSON.stringify({ product }),
  });
}

export function updateProduct(id, product) {
  return apiRequest(`/products/${id}`, {
    method: 'PATCH',
    body: JSON.stringify({ product }),
  });
}

export function deleteProduct(id) {
  return apiRequest(`/products/${id}`, {
    method: 'DELETE',
  });
}

export function deactivateProduct(id) {
  return apiRequest(`/admin/products/${id}/deactivate`, {
    method: 'PATCH',
  });
}

export function uploadProductImages(id, files) {
  const formData = new FormData();

  Array.from(files).forEach((file) => {
    formData.append('images[]', file);
  });

  return apiRequest(`/products/${id}/images`, {
    method: 'POST',
    body: formData,
  });
}

export function deleteProductImage(productId, imageId) {
  return apiRequest(`/products/${productId}/images/${imageId}`, {
    method: 'DELETE',
  });
}