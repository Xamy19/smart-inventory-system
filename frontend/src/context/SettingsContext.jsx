import { createContext, useCallback, useMemo, useState } from 'react';
import { SETTINGS_STORAGE_KEY } from '../utils/auth';
import { CURRENCY_OPTIONS, formatCurrency } from '../utils/format';

export const SettingsContext = createContext(null);

const DEFAULT_SETTINGS = {
  currencyCode: 'USD',
  pageSize: 20,
  compactTables: false,
};

function loadSettings() {
  try {
    const raw = localStorage.getItem(SETTINGS_STORAGE_KEY);
    if (!raw) return DEFAULT_SETTINGS;
    const parsed = JSON.parse(raw);
    return {
      ...DEFAULT_SETTINGS,
      ...parsed,
    };
  } catch {
    return DEFAULT_SETTINGS;
  }
}

export function SettingsProvider({ children }) {
  const [settings, setSettings] = useState(loadSettings);

  const updateSettings = useCallback((patch) => {
    setSettings((prev) => {
      const next = { ...prev, ...patch };
      localStorage.setItem(SETTINGS_STORAGE_KEY, JSON.stringify(next));
      return next;
    });
  }, []);

  const resetSettings = useCallback(() => {
    localStorage.setItem(SETTINGS_STORAGE_KEY, JSON.stringify(DEFAULT_SETTINGS));
    setSettings(DEFAULT_SETTINGS);
  }, []);

  const currency = useMemo(
    () => CURRENCY_OPTIONS.find((c) => c.code === settings.currencyCode) || CURRENCY_OPTIONS[0],
    [settings.currencyCode]
  );

  const formatMoney = useCallback((val) => formatCurrency(val, currency.symbol), [currency.symbol]);

  const value = useMemo(
    () => ({
      ...settings,
      currency,
      formatMoney,
      updateSettings,
      resetSettings,
    }),
    [settings, currency, formatMoney, updateSettings, resetSettings]
  );

  return <SettingsContext.Provider value={value}>{children}</SettingsContext.Provider>;
}
