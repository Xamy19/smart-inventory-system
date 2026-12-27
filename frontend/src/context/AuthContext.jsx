import { createContext, useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { setUnauthorizedHandler } from '../services/apiClient';
import * as authService from '../services/authService';
import { AUTH_STORAGE_KEY, getTokenExpiryDate, isTokenExpired } from '../utils/auth';

export const AuthContext = createContext(null);

function loadInitialSession() {
  try {
    const raw = localStorage.getItem(AUTH_STORAGE_KEY);
    if (!raw) return { token: null, user: null };
    const parsed = JSON.parse(raw);
    if (!parsed?.token || isTokenExpired(parsed.token)) {
      localStorage.removeItem(AUTH_STORAGE_KEY);
      return { token: null, user: null };
    }
    return { token: parsed.token, user: parsed.user || null };
  } catch {
    localStorage.removeItem(AUTH_STORAGE_KEY);
    return { token: null, user: null };
  }
}

export function AuthProvider({ children }) {
  const [session, setSession] = useState(loadInitialSession);
  const [sessionMessage, setSessionMessage] = useState('');
  const expiryTimerRef = useRef(null);

  const clearSession = useCallback((message = '') => {
    if (expiryTimerRef.current) {
      clearTimeout(expiryTimerRef.current);
      expiryTimerRef.current = null;
    }
    localStorage.removeItem(AUTH_STORAGE_KEY);
    setSession({ token: null, user: null });
    setSessionMessage(message);
  }, []);

  const persistSession = useCallback((authData) => {
    const next = { token: authData.token, user: authData.user };
    localStorage.setItem(AUTH_STORAGE_KEY, JSON.stringify(next));
    setSession(next);
    setSessionMessage('');
  }, []);

  useEffect(() => {
    setUnauthorizedHandler((msg) => {
      clearSession(msg || 'Session expired. Please sign in again.');
    });
    return () => setUnauthorizedHandler(null);
  }, [clearSession]);

  useEffect(() => {
    if (expiryTimerRef.current) {
      clearTimeout(expiryTimerRef.current);
      expiryTimerRef.current = null;
    }
    if (!session.token) return undefined;

    const expiryDate = getTokenExpiryDate(session.token);
    if (!expiryDate) return undefined;

    const remainingMs = expiryDate.getTime() - Date.now();
    if (remainingMs <= 0) {
      clearSession('Your session has expired. Please sign in again.');
      return undefined;
    }

    // Cap setTimeout delay at ~24 days to avoid 32-bit overflow
    const safeDelay = Math.min(remainingMs, 2147483000);
    expiryTimerRef.current = setTimeout(() => {
      if (isTokenExpired(session.token)) {
        clearSession('Your session has expired. Please sign in again.');
      }
    }, safeDelay);

    return () => {
      if (expiryTimerRef.current) {
        clearTimeout(expiryTimerRef.current);
        expiryTimerRef.current = null;
      }
    };
  }, [session.token, clearSession]);

  const login = useCallback(
    async (credentials) => {
      const data = await authService.login(credentials);
      persistSession(data);
      return data;
    },
    [persistSession]
  );

  const register = useCallback(
    async (payload) => {
      const data = await authService.register(payload);
      persistSession(data);
      return data;
    },
    [persistSession]
  );

  const logout = useCallback(() => {
    clearSession('');
  }, [clearSession]);

  const value = useMemo(
    () => ({
      token: session.token,
      user: session.user,
      isAuthenticated: Boolean(session.token && session.user),
      isAdmin: session.user?.role === 'admin',
      isStaff: session.user?.role === 'staff',
      tokenExpiresAt: session.token ? getTokenExpiryDate(session.token) : null,
      sessionMessage,
      clearSessionMessage: () => setSessionMessage(''),
      login,
      register,
      logout,
    }),
    [session, sessionMessage, login, register, logout]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}
