import apiClient from './apiClient';

export async function getPurchases(params = {}) {
  const cleaned = Object.fromEntries(
    Object.entries(params).filter(([, v]) => v !== '' && v !== undefined && v !== null)
  );
  const { data } = await apiClient.get('/purchases', { params: cleaned });
  return { items: data.data, meta: data.meta };
}

export async function createPurchase(payload) {
  const { data } = await apiClient.post('/purchases', payload);
  return data.data;
}
