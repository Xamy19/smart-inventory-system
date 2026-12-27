import apiClient from './apiClient';

export async function getDashboardSummary() {
  const { data } = await apiClient.get('/dashboard/summary');
  return data.data;
}

export async function getMonthlySales(year) {
  const params = year ? { year } : {};
  const { data } = await apiClient.get('/dashboard/monthly-sales', { params });
  return data.data;
}

export async function getLowStockProducts(threshold) {
  const params = threshold !== '' && threshold !== undefined && threshold !== null ? { threshold } : {};
  const { data } = await apiClient.get('/dashboard/low-stock', { params });
  return data.data;
}
