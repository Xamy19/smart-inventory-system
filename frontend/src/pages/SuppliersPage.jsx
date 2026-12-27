import { useCallback, useEffect, useMemo, useState } from 'react';
import { Plus, Truck, RefreshCw } from 'lucide-react';
import { getSuppliers, createSupplier } from '../services/supplierService';
import { useAuth } from '../hooks/useAuth';
import { useSettings } from '../hooks/useSettings';
import { useToast } from '../components/common/ToastProvider';
import PageHeader from '../components/common/PageHeader';
import LoadingState from '../components/common/LoadingState';
import EmptyState from '../components/common/EmptyState';
import StatusBadge from '../components/common/StatusBadge';
import Alert from '../components/common/Alert';
import Modal from '../components/common/Modal';
import { getErrorMessage } from '../utils/errors';
import { formatDate, formatNumber } from '../utils/format';

const EMPTY_SUPPLIER = {
  company_name: '',
  contact_name: '',
  email: '',
  phone: '',
  address: '',
  city: '',
  country: 'Bangladesh',
};

export default function SuppliersPage() {
  const { isAdmin } = useAuth();
  const { formatMoney } = useSettings();
  const toast = useToast();

  const [suppliers, setSuppliers] = useState([]);
  const [allCities, setAllCities] = useState([]);
  const [cityFilter, setCityFilter] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [form, setForm] = useState(EMPTY_SUPPLIER);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState('');

  const loadSuppliers = useCallback(async (city) => {
    setLoading(true);
    setError('');
    try {
      const data = await getSuppliers(city ? { city } : {});
      const list = Array.isArray(data) ? data : [];
      setSuppliers(list);
      if (!city) {
        const unique = [...new Set(list.map((s) => s.city).filter(Boolean))].sort();
        setAllCities(unique);
      }
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadSuppliers(cityFilter);
  }, [loadSuppliers, cityFilter]);

  const totalSpend = useMemo(
    () => suppliers.reduce((sum, s) => sum + Number(s.total_spend || 0), 0),
    [suppliers]
  );

  const handleSubmit = async (e) => {
    e.preventDefault();
    setFormError('');
    setSubmitting(true);
    try {
      await createSupplier({
        company_name: form.company_name.trim(),
        contact_name: form.contact_name.trim(),
        email: form.email.trim(),
        phone: form.phone.trim(),
        address: form.address.trim() || null,
        city: form.city.trim() || null,
        country: form.country.trim() || 'Bangladesh',
      });
      toast.success('Supplier created successfully.');
      setModalOpen(false);
      setForm(EMPTY_SUPPLIER);
      await loadSuppliers(cityFilter);
    } catch (err) {
      setFormError(getErrorMessage(err));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div>
      <PageHeader
        title="Suppliers"
        description={`Vendor directory and purchase spend summary (${formatMoney(totalSpend)} shown).`}
        actions={
          <>
            <button type="button" className="btn-secondary" onClick={() => loadSuppliers(cityFilter)} disabled={loading}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            {isAdmin && (
              <button type="button" className="btn-primary" onClick={() => { setFormError(''); setModalOpen(true); }}>
                <Plus className="h-4 w-4" />
                Add Supplier
              </button>
            )}
          </>
        }
      />

      <div className="card mb-4 flex flex-wrap items-center justify-between gap-3 p-4">
        <div className="flex items-center gap-2">
          <label htmlFor="city-filter" className="text-xs font-medium uppercase tracking-wide text-slate-500">
            Filter by City
          </label>
          <select
            id="city-filter"
            value={cityFilter}
            onChange={(e) => setCityFilter(e.target.value)}
            className="input w-44 py-1.5"
          >
            <option value="">All Cities</option>
            {allCities.map((c) => (
              <option key={c} value={c}>
                {c}
              </option>
            ))}
          </select>
        </div>
        <p className="text-xs text-slate-500">{formatNumber(suppliers.length)} suppliers listed</p>
      </div>

      {error && (
        <Alert type="error" className="mb-4">
          {error}
        </Alert>
      )}

      <div className="card overflow-hidden">
        {loading ? (
          <LoadingState message="Loading suppliers..." />
        ) : suppliers.length === 0 ? (
          <EmptyState icon={Truck} title="No suppliers found" description="Try clearing the city filter or add a new supplier." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-50">
                <tr>
                  <th className="th">Company</th>
                  <th className="th">Contact</th>
                  <th className="th">City</th>
                  <th className="th text-right">Orders</th>
                  <th className="th text-right">Units</th>
                  <th className="th text-right">Total Spend</th>
                  <th className="th">Last Purchase</th>
                  <th className="th">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {suppliers.map((sup) => (
                  <tr key={sup.supplier_id} className="hover:bg-slate-50/70">
                    <td className="td">
                      <p className="font-medium text-slate-900">{sup.company_name}</p>
                      <p className="text-xs text-slate-400">{sup.email}</p>
                    </td>
                    <td className="td">
                      <p className="text-slate-800">{sup.contact_name}</p>
                      <p className="text-xs text-slate-400">{sup.phone}</p>
                    </td>
                    <td className="td text-slate-600">{sup.city || '—'}</td>
                    <td className="td text-right">{formatNumber(sup.total_purchase_orders)}</td>
                    <td className="td text-right">{formatNumber(sup.total_units_supplied)}</td>
                    <td className="td text-right font-semibold text-slate-900">{formatMoney(sup.total_spend)}</td>
                    <td className="td text-xs text-slate-500">{formatDate(sup.last_purchase_date)}</td>
                    <td className="td">
                      <StatusBadge status={sup.is_active ? 'ACTIVE' : 'INACTIVE'} />
                    </td>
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
        title="Add Supplier"
        size="lg"
        footer={
          <>
            <button type="button" className="btn-secondary" onClick={() => setModalOpen(false)} disabled={submitting}>
              Cancel
            </button>
            <button type="submit" form="supplier-form" className="btn-primary" disabled={submitting}>
              {submitting ? 'Creating...' : 'Create Supplier'}
            </button>
          </>
        }
      >
        <form id="supplier-form" onSubmit={handleSubmit} className="space-y-4">
          {formError && <Alert type="error">{formError}</Alert>}
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label" htmlFor="sup_company">Company Name *</label>
              <input
                id="sup_company"
                className="input"
                value={form.company_name}
                onChange={(e) => setForm((p) => ({ ...p, company_name: e.target.value }))}
                required
                minLength={2}
                maxLength={150}
              />
            </div>
            <div>
              <label className="label" htmlFor="sup_contact">Contact Person *</label>
              <input
                id="sup_contact"
                className="input"
                value={form.contact_name}
                onChange={(e) => setForm((p) => ({ ...p, contact_name: e.target.value }))}
                required
                minLength={2}
                maxLength={100}
              />
            </div>
            <div>
              <label className="label" htmlFor="sup_email">Email *</label>
              <input
                id="sup_email"
                type="email"
                className="input"
                value={form.email}
                onChange={(e) => setForm((p) => ({ ...p, email: e.target.value }))}
                required
              />
            </div>
            <div>
              <label className="label" htmlFor="sup_phone">Phone *</label>
              <input
                id="sup_phone"
                className="input"
                value={form.phone}
                onChange={(e) => setForm((p) => ({ ...p, phone: e.target.value }))}
                placeholder="+880-1711-000000"
                required
                minLength={5}
                maxLength={30}
              />
            </div>
            <div>
              <label className="label" htmlFor="sup_city">City</label>
              <input
                id="sup_city"
                className="input"
                value={form.city}
                onChange={(e) => setForm((p) => ({ ...p, city: e.target.value }))}
                maxLength={100}
              />
            </div>
            <div>
              <label className="label" htmlFor="sup_country">Country</label>
              <input
                id="sup_country"
                className="input"
                value={form.country}
                onChange={(e) => setForm((p) => ({ ...p, country: e.target.value }))}
                maxLength={100}
              />
            </div>
          </div>
          <div>
            <label className="label" htmlFor="sup_address">Address</label>
            <input
              id="sup_address"
              className="input"
              value={form.address}
              onChange={(e) => setForm((p) => ({ ...p, address: e.target.value }))}
              maxLength={255}
            />
          </div>
        </form>
      </Modal>
    </div>
  );
}
