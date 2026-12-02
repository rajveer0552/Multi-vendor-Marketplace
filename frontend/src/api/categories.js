import { apiRequest } from './client';

export function getCategories(page = 1) {
  return apiRequest(`/categories?page=${page}`);
}

export function getCategory(id) {
  return apiRequest(`/categories/${id}`);
}

export function createCategory(category) {
  return apiRequest('/admin/categories', {
    method: 'POST',
    body: JSON.stringify({ category }),
  });
}

export function updateCategory(id, category) {
  return apiRequest(`/admin/categories/${id}`, {
    method: 'PATCH',
    body: JSON.stringify({ category }),
  });
}

export async function getAllCategories() {
  const firstPage = await getCategories();

  const categories = [...firstPage.categories];
  const totalPages = firstPage.pagination.total_pages;

  for (let page = 2; page <= totalPages; page += 1) {
    const response = await getCategories(page);
    categories.push(...response.categories);
  }

  return categories;
}