import apiClient from './apiClient';

export async function getProducts(params = {}) {
  const cleaned = Object.fromEntries(
    Object.entries(params).filter(([, v]) => v !== '' && v !== undefined && v !== null)
  );
  const { data } = await apiClient.get('/products', { params: cleaned });
  return { items: data.data, meta: data.meta };
}

export async function getProductById(id) {
  const { data } = await apiClient.get(`/products/${id}`);
  return data.data;
}

export async function createProduct(payload) {
  const { data } = await apiClient.post('/products', payload);
  return data.data;
}

export async function updateProduct(id, payload) {
  const { data } = await apiClient.put(`/products/${id}`, payload);
  return data.data;
}

export async function deleteProduct(id) {
  const { data } = await apiClient.delete(`/products/${id}`);
  return data;
}
