import { useState } from 'react';
import { UserPlus, ShieldCheck } from 'lucide-react';
import { register as registerAccount } from '../services/authService';
import { useAuth } from '../hooks/useAuth';
import { useToast } from '../components/common/ToastProvider';
import PageHeader from '../components/common/PageHeader';
import StatusBadge from '../components/common/StatusBadge';
import Alert from '../components/common/Alert';
import { getErrorMessage } from '../utils/errors';

export default function UsersPage() {
  const { user } = useAuth();
  const toast = useToast();

  const [form, setForm] = useState({ full_name: '', email: '', password: '' });
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [createdUsers, setCreatedUsers] = useState([]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    if (form.password.length < 8) {
      setError('Password must be at least 8 characters long.');
      return;
    }

    setSubmitting(true);
    try {
      // Uses existing POST /api/auth/register directly without replacing the admin's active JWT session
      const result = await registerAccount({
        full_name: form.full_name.trim(),
        email: form.email.trim(),
        password: form.password,
      });
      setCreatedUsers((prev) => [result.user, ...prev]);
      setForm({ full_name: '', email: '', password: '' });
      toast.success(`Staff account created for ${result.user.full_name}.`);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div>
      <PageHeader
        title="User Management"
        description="Admin-only account provisioning using existing authentication endpoints."
      />

      <Alert type="info" className="mb-6" title="Backend API Scope Notice">
        The Day 1 backend exposes <code>POST /api/auth/register</code> (always creates a{' '}
        <strong>staff</strong> account) and <code>POST /api/auth/login</code>. Listing all users,
        promoting roles, or deactivating accounts requires adding <code>/api/users</code> endpoints on
        the backend in a future phase.
      </Alert>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        {/* Provision New Staff Account */}
        <div className="card p-6">
          <div className="mb-4 flex items-center gap-2.5">
            <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand-50 text-brand-600">
              <UserPlus className="h-5 w-5" />
            </div>
            <div>
              <h2 className="text-base font-semibold text-slate-900">Register Staff Account</h2>
              <p className="text-xs text-slate-500">Creates a new user without switching your admin session</p>
            </div>
          </div>

          <form onSubmit={handleSubmit} className="space-y-4">
            {error && <Alert type="error">{error}</Alert>}

            <div>
              <label className="label" htmlFor="u_name">Full Name *</label>
              <input
                id="u_name"
                className="input"
                value={form.full_name}
                onChange={(e) => setForm((p) => ({ ...p, full_name: e.target.value }))}
                placeholder="e.g., Ayesha Rahman"
                minLength={2}
                maxLength={100}
                required
              />
            </div>

            <div>
              <label className="label" htmlFor="u_email">Email Address *</label>
              <input
                id="u_email"
                type="email"
                className="input"
                value={form.email}
                onChange={(e) => setForm((p) => ({ ...p, email: e.target.value }))}
                placeholder="ayesha@smartinv.local"
                required
              />
            </div>

            <div>
              <label className="label" htmlFor="u_pass">Temporary Password *</label>
              <input
                id="u_pass"
                type="password"
                className="input"
                value={form.password}
                onChange={(e) => setForm((p) => ({ ...p, password: e.target.value }))}
                placeholder="Minimum 8 characters"
                minLength={8}
                maxLength={72}
                required
              />
            </div>

            <button type="submit" className="btn-primary w-full" disabled={submitting}>
              {submitting ? 'Creating Staff Account...' : 'Create Staff Account'}
            </button>
          </form>
        </div>

        {/* Active Admin & Newly Created Accounts */}
        <div className="space-y-6">
          <div className="card p-6">
            <div className="mb-4 flex items-center gap-2.5">
              <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-emerald-50 text-emerald-600">
                <ShieldCheck className="h-5 w-5" />
              </div>
              <div>
                <h2 className="text-base font-semibold text-slate-900">Current Admin Session</h2>
                <p className="text-xs text-slate-500">Authenticated via JWT Bearer token</p>
              </div>
            </div>
            <dl className="space-y-2.5 text-sm">
              <div className="flex justify-between">
                <dt className="text-slate-500">User ID</dt>
                <dd className="font-mono text-slate-900">#{user?.user_id}</dd>
              </div>
              <div className="flex justify-between">
                <dt className="text-slate-500">Full Name</dt>
                <dd className="font-medium text-slate-900">{user?.full_name}</dd>
              </div>
              <div className="flex justify-between">
                <dt className="text-slate-500">Email</dt>
                <dd className="text-slate-900">{user?.email}</dd>
              </div>
              <div className="flex justify-between items-center">
                <dt className="text-slate-500">Role</dt>
                <dd><StatusBadge status={user?.role} /></dd>
              </div>
            </dl>
          </div>

          {createdUsers.length > 0 && (
            <div className="card overflow-hidden">
              <div className="border-b border-slate-200 px-5 py-3.5">
                <h3 className="text-sm font-semibold text-slate-900">Accounts Created This Session</h3>
              </div>
              <ul className="divide-y divide-slate-100">
                {createdUsers.map((u) => (
                  <li key={u.user_id} className="flex items-center justify-between px-5 py-3 text-sm">
                    <div>
                      <p className="font-medium text-slate-900">{u.full_name}</p>
                      <p className="text-xs text-slate-500">{u.email}</p>
                    </div>
                    <StatusBadge status={u.role} />
                  </li>
                ))}
              </ul>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
