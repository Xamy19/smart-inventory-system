import { useCallback, useEffect, useState } from 'react';
import { Plus, Search, Users, RefreshCw } from 'lucide-react';
import { getCustomers, createCustomer } from '../services/customerService';
import { useSettings } from '../hooks/useSettings';
import { useDebounce } from '../hooks/useDebounce';
import { useToast } from '../components/common/ToastProvider';
import PageHeader from '../components/common/PageHeader';
import LoadingState from '../components/common/LoadingState';
import EmptyState from '../components/common/EmptyState';
import Alert from '../components/common/Alert';
import Modal from '../components/common/Modal';
import { getErrorMessage } from '../utils/errors';
import { formatDate, formatNumber } from '../utils/format';

const EMPTY_CUSTOMER = {
  full_name: '',
  email: '',
  phone: '',
  address: '',
  city: '',
};

export default function CustomersPage() {
  const { formatMoney } = useSettings();
  const toast = useToast();

  const [customers, setCustomers] = useState([]);
  const [search, setSearch] = useState('');
  const [cityFilter, setCityFilter] = useState('');
  const [cities, setCities] = useState([]);
  const debouncedSearch = useDebounce(search, 300);

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [form, setForm] = useState(EMPTY_CUSTOMER);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState('');

  const loadCustomers = useCallback(async (q, city) => {
    setLoading(true);
    setError('');
    try {
      const data = await getCustomers({ search: q, city });
      const list = Array.isArray(data) ? data : [];
      setCustomers(list);
      if (!q && !city) {
        setCities([...new Set(list.map((c) => c.city).filter(Boolean))].sort());
      }
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadCustomers(debouncedSearch, cityFilter);
  }, [loadCustomers, debouncedSearch, cityFilter]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setFormError('');
    setSubmitting(true);
    try {
      await createCustomer({
        full_name: form.full_name.trim(),
        email: form.email.trim() || null,
        phone: form.phone.trim(),
        address: form.address.trim() || null,
        city: form.city.trim() || null,
      });
      toast.success('Customer added successfully.');
      setModalOpen(false);
      setForm(EMPTY_CUSTOMER);
      await loadCustomers(debouncedSearch, cityFilter);
    } catch (err) {
      setFormError(getErrorMessage(err));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div>
      <PageHeader
        title="Customers"
        description="Customer directory with completed order counts and lifetime spend."
        actions={
          <>
            <button
              type="button"
              className="btn-secondary"
              onClick={() => loadCustomers(debouncedSearch, cityFilter)}
              disabled={loading}
            >
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            <button type="button" className="btn-primary" onClick={() => { setFormError(''); setModalOpen(true); }}>
              <Plus className="h-4 w-4" />
              Add Customer
            </button>
          </>
        }
      />

      <div className="card mb-4 flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
        <div className="flex flex-1 flex-col gap-3 sm:flex-row">
          <div className="relative flex-1 max-w-md">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
            <input
              className="input pl-9"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search by name, phone, or email..."
            />
          </div>
          <select
            value={cityFilter}
            onChange={(e) => setCityFilter(e.target.value)}
            className="input sm:w-44"
            aria-label="Filter by city"
          >
            <option value="">All Cities</option>
            {cities.map((c) => (
              <option key={c} value={c}>
                {c}
              </option>
            ))}
          </select>
        </div>
        <p className="text-xs text-slate-500">{formatNumber(customers.length)} customers</p>
      </div>

      {error && (
        <Alert type="error" className="mb-4">
          {error}
        </Alert>
      )}

      <div className="card overflow-hidden">
        {loading ? (
          <LoadingState message="Loading customers..." />
        ) : customers.length === 0 ? (
          <EmptyState icon={Users} title="No customers found" description="Try adjusting your search or add a new customer." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-50">
                <tr>
                  <th className="th">Customer</th>
                  <th className="th">Phone</th>
                  <th className="th">City</th>
                  <th className="th text-right">Orders</th>
                  <th className="th text-right">Total Spent</th>
                  <th className="th">Last Order</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {customers.map((cu) => (
                  <tr key={cu.customer_id} className="hover:bg-slate-50/70">
                    <td className="td">
                      <p className="font-medium text-slate-900">{cu.full_name}</p>
                      <p className="text-xs text-slate-400">{cu.email || 'No email'}</p>
                    </td>
                    <td className="td text-slate-600">{cu.phone}</td>
                    <td className="td text-slate-600">{cu.city || '—'}</td>
                    <td className="td text-right font-medium">{formatNumber(cu.total_orders)}</td>
                    <td className="td text-right font-semibold text-slate-900">{formatMoney(cu.total_spent)}</td>
                    <td className="td text-xs text-slate-500">{formatDate(cu.last_order_date)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      <Modal
        open={modalOpen}
        onClose={submitting ? undefined : () => setModalOpen(false)}
        title="Add Customer"
        size="md"
        footer={
          <>
            <button type="button" className="btn-secondary" onClick={() => setModalOpen(false)} disabled={submitting}>
              Cancel
            </button>
            <button type="submit" form="customer-form" className="btn-primary" disabled={submitting}>
              {submitting ? 'Saving...' : 'Create Customer'}
            </button>
          </>
        }
      >
        <form id="customer-form" onSubmit={handleSubmit} className="space-y-4">
          {formError && <Alert type="error">{formError}</Alert>}
          <div>
            <label className="label" htmlFor="cu_name">Full Name *</label>
            <input
              id="cu_name"
              className="input"
              value={form.full_name}
              onChange={(e) => setForm((p) => ({ ...p, full_name: e.target.value }))}
              required
              minLength={2}
              maxLength={120}
            />
          </div>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label" htmlFor="cu_phone">Phone *</label>
              <input
                id="cu_phone"
                className="input"
                value={form.phone}
                onChange={(e) => setForm((p) => ({ ...p, phone: e.target.value }))}
                required
                minLength={5}
                maxLength={30}
              />
            </div>
            <div>
              <label className="label" htmlFor="cu_email">Email</label>
              <input
                id="cu_email"
                type="email"
                className="input"
                value={form.email}
                onChange={(e) => setForm((p) => ({ ...p, email: e.target.value }))}
              />
            </div>
          </div>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label" htmlFor="cu_city">City</label>
              <input
                id="cu_city"
                className="input"
                value={form.city}
                onChange={(e) => setForm((p) => ({ ...p, city: e.target.value }))}
                maxLength={100}
              />
            </div>
            <div>
              <label className="label" htmlFor="cu_address">Address</label>
              <input
                id="cu_address"
                className="input"
                value={form.address}
                onChange={(e) => setForm((p) => ({ ...p, address: e.target.value }))}
                maxLength={255}
              />
            </div>
          </div>
        </form>
      </Modal>
    </div>
  );
}
