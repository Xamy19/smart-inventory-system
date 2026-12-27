import apiClient from './apiClient';

export async function getSales(params = {}) {
  const cleaned = Object.fromEntries(
    Object.entries(params).filter(([, v]) => v !== '' && v !== undefined && v !== null)
  );
  const { data } = await apiClient.get('/sales', { params: cleaned });
  return { items: data.data, meta: data.meta };
}

export async function getSaleById(id) {
  const { data } = await apiClient.get(`/sales/${id}`);
  return data.data;
}

export async function createSale(payload) {
  const { data } = await apiClient.post('/sales', payload);
  return data.data;
}
