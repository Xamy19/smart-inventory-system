import axios from 'axios';
import { AUTH_STORAGE_KEY, isTokenExpired } from '../utils/auth';

export const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL || '/api').replace(/\/+$/, '');

let unauthorizedHandler = null;

export function setUnauthorizedHandler(fn) {
  unauthorizedHandler = fn;
}

export function getStoredToken() {
  try {
    const raw = localStorage.getItem(AUTH_STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw);
    return parsed?.token || null;
  } catch {
    return null;
  }
}

const apiClient = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
  timeout: 15000,
});

apiClient.interceptors.request.use((config) => {
  if (!config.skipAuth) {
    const token = getStoredToken();
    if (token) {
      if (isTokenExpired(token)) {
        if (unauthorizedHandler) unauthorizedHandler('Session expired. Please sign in again.');
        return Promise.reject(new axios.Cancel('Token expired'));
      }
      config.headers.Authorization = `Bearer ${token}`;
    }
  }
  return config;
});

apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    const status = error?.response?.status;
    const isAuthEndpoint = error?.config?.url?.startsWith('/auth/login') || error?.config?.url?.startsWith('/auth/register');

    if (status === 401 && !isAuthEndpoint && unauthorizedHandler) {
      const msg = error?.response?.data?.message || 'Your session has expired. Please sign in again.';
      unauthorizedHandler(msg);
    }
    return Promise.reject(error);
  }
);

export default apiClient;
