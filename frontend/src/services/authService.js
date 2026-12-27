import apiClient from './apiClient';

export async function checkHealth() {
  const { data } = await apiClient.get('/health', { skipAuth: true });
  return data;
}

export async function login(credentials) {
  const { data } = await apiClient.post('/auth/login', credentials, { skipAuth: true });
  return data.data;
}

export async function register(payload) {
  const { data } = await apiClient.post('/auth/register', payload, { skipAuth: true });
  return data.data;
}
