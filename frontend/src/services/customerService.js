import apiClient from './apiClient';

export async function getCustomers(params = {}) {
  const cleaned = Object.fromEntries(
    Object.entries(params).filter(([, v]) => v !== '' && v !== undefined && v !== null)
  );
  const { data } = await apiClient.get('/customers', { params: cleaned });
  return data.data;
}

export async function createCustomer(payload) {
  const { data } = await apiClient.post('/customers', payload);
  return data.data;
}
