import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { LogOut, RefreshCw, Server, CheckCircle2, AlertCircle } from 'lucide-react';
import { checkHealth } from '../services/authService';
import { API_BASE_URL } from '../services/apiClient';
import { useAuth } from '../hooks/useAuth';
import { useSettings } from '../hooks/useSettings';
import { useToast } from '../components/common/ToastProvider';
import PageHeader from '../components/common/PageHeader';
import StatusBadge from '../components/common/StatusBadge';
import { CURRENCY_OPTIONS, formatDateTime } from '../utils/format';

export default function SettingsPage() {
  const { user, tokenExpiresAt, logout } = useAuth();
  const { currencyCode, pageSize, updateSettings, resetSettings } = useSettings();
  const toast = useToast();
  const navigate = useNavigate();

  const [health, setHealth] = useState({ status: 'checking', message: 'Checking API...' });

  const runHealthCheck = async () => {
    setHealth({ status: 'checking', message: 'Checking API...' });
    try {
      const res = await checkHealth();
      setHealth({ status: 'ok', message: res?.message || 'API is healthy' });
    } catch {
      setHealth({ status: 'error', message: 'Unable to reach backend API' });
    }
  };

  useEffect(() => {
    runHealthCheck();
  }, []);

  const handleLogout = () => {
    logout();
    navigate('/login', { replace: true });
  };

  return (
    <div>
      <PageHeader
        title="Profile & Settings"
        description="Your authenticated profile, display preferences, and backend connection status."
      />

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        {/* Profile Card */}
        <div className="card p-6">
          <h2 className="text-base font-semibold text-slate-900">Account Profile</h2>
          <p className="mb-5 text-xs text-slate-500">Details from your authenticated JWT session</p>

          <dl className="space-y-3 text-sm">
            <div className="flex justify-between border-b border-slate-100 pb-2.5">
              <dt className="text-slate-500">User ID</dt>
              <dd className="font-mono text-slate-900">#{user?.user_id}</dd>
            </div>
            <div className="flex justify-between border-b border-slate-100 pb-2.5">
              <dt className="text-slate-500">Full Name</dt>
              <dd className="font-medium text-slate-900">{user?.full_name}</dd>
            </div>
            <div className="flex justify-between border-b border-slate-100 pb-2.5">
              <dt className="text-slate-500">Email</dt>
              <dd className="text-slate-900">{user?.email}</dd>
            </div>
            <div className="flex items-center justify-between border-b border-slate-100 pb-2.5">
              <dt className="text-slate-500">Role</dt>
              <dd><StatusBadge status={user?.role} /></dd>
            </div>
            <div className="flex justify-between pb-1">
              <dt className="text-slate-500">Session Expires</dt>
              <dd className="text-xs font-medium text-slate-700">{tokenExpiresAt ? formatDateTime(tokenExpiresAt) : '—'}</dd>
            </div>
          </dl>

          <div className="mt-6">
            <button type="button" className="btn-secondary w-full" onClick={handleLogout}>
              <LogOut className="h-4 w-4" />
              Sign out of this device
            </button>
          </div>
        </div>

        {/* Display Preferences */}
        <div className="card p-6">
          <h2 className="text-base font-semibold text-slate-900">Display Preferences</h2>
          <p className="mb-5 text-xs text-slate-500">Saved locally in your browser</p>

          <div className="space-y-4">
            <div>
              <label className="label" htmlFor="pref_currency">Currency Symbol</label>
              <select
                id="pref_currency"
                className="input"
                value={currencyCode}
                onChange={(e) => {
                  updateSettings({ currencyCode: e.target.value });
                  toast.success('Currency preference updated.');
                }}
              >
                {CURRENCY_OPTIONS.map((c) => (
                  <option key={c.code} value={c.code}>
                    {c.label}
                  </option>
                ))}
              </select>
              <p className="mt-1 text-xs text-slate-400">Formatting only; does not convert stored database values.</p>
            </div>

            <div>
              <label className="label" htmlFor="pref_pagesize">Default Table Page Size</label>
              <select
                id="pref_pagesize"
                className="input"
                value={pageSize}
                onChange={(e) => {
                  updateSettings({ pageSize: Number(e.target.value) });
                  toast.success('Page size updated.');
                }}
              >
                {[10, 20, 50, 100].map((size) => (
                  <option key={size} value={size}>
                    {size} rows per page
                  </option>
                ))}
              </select>
            </div>

            <button
              type="button"
              className="btn-secondary"
              onClick={() => {
                resetSettings();
                toast.info('Display preferences reset to defaults.');
              }}
            >
              Reset Preferences
            </button>
          </div>
        </div>

        {/* API Connection Status */}
        <div className="card p-6 lg:col-span-2">
          <div className="flex flex-wrap items-center justify-between gap-4">
            <div className="flex items-start gap-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-slate-100 text-slate-600">
                <Server className="h-5 w-5" />
              </div>
              <div>
                <h2 className="text-base font-semibold text-slate-900">Backend API Connection</h2>
                <p className="text-xs text-slate-500">
                  Base URL: <code className="rounded bg-slate-100 px-1.5 py-0.5 text-slate-700">{API_BASE_URL}</code>
                </p>
                <div className="mt-2 flex items-center gap-1.5 text-sm">
                  {health.status === 'ok' ? (
                    <CheckCircle2 className="h-4 w-4 text-emerald-600" />
                  ) : health.status === 'error' ? (
                    <AlertCircle className="h-4 w-4 text-rose-600" />
                  ) : (
                    <RefreshCw className="h-4 w-4 animate-spin text-slate-400" />
                  )}
                  <span
                    className={
                      health.status === 'ok'
                        ? 'font-medium text-emerald-700'
                        : health.status === 'error'
                        ? 'font-medium text-rose-600'
                        : 'text-slate-500'
                    }
                  >
                    {health.message}
                  </span>
                </div>
              </div>
            </div>
            <button type="button" className="btn-secondary" onClick={runHealthCheck}>
              <RefreshCw className="h-4 w-4" />
              Test Connection
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
