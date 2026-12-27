import apiClient from './apiClient';

export async function getSuppliers(params = {}) {
  const cleaned = Object.fromEntries(
    Object.entries(params).filter(([, v]) => v !== '' && v !== undefined && v !== null)
  );
  const { data } = await apiClient.get('/suppliers', { params: cleaned });
  return data.data;
}

export async function createSupplier(payload) {
  const { data } = await apiClient.post('/suppliers', payload);
  return data.data;
}
