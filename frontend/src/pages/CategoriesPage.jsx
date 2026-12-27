import { useCallback, useEffect, useState } from 'react';
import { Plus, Tags, RefreshCw } from 'lucide-react';
import { getCategories, createCategory } from '../services/categoryService';
import { useAuth } from '../hooks/useAuth';
import { useToast } from '../components/common/ToastProvider';
import PageHeader from '../components/common/PageHeader';
import LoadingState from '../components/common/LoadingState';
import EmptyState from '../components/common/EmptyState';
import Alert from '../components/common/Alert';
import Modal from '../components/common/Modal';
import { getErrorMessage } from '../utils/errors';
import { formatDate, formatNumber } from '../utils/format';

export default function CategoriesPage() {
  const { isAdmin } = useAuth();
  const toast = useToast();

  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [form, setForm] = useState({ category_name: '', description: '' });
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState('');

  const loadCategories = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const data = await getCategories();
      setCategories(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadCategories();
  }, [loadCategories]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setFormError('');
    setSubmitting(true);
    try {
      await createCategory({
        category_name: form.category_name.trim(),
        description: form.description.trim() || null,
      });
      toast.success('Category created successfully.');
      setModalOpen(false);
      setForm({ category_name: '', description: '' });
      await loadCategories();
    } catch (err) {
      setFormError(getErrorMessage(err));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div>
      <PageHeader
        title="Categories"
        description="Product classification hierarchy with active SKU and stock counts."
        actions={
          <>
            <button type="button" className="btn-secondary" onClick={loadCategories} disabled={loading}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            {isAdmin && (
              <button type="button" className="btn-primary" onClick={() => { setFormError(''); setModalOpen(true); }}>
                <Plus className="h-4 w-4" />
                Add Category
              </button>
            )}
          </>
        }
      />

      {error && (
        <Alert type="error" className="mb-4">
          {error}
        </Alert>
      )}

      <div className="card overflow-hidden">
        {loading ? (
          <LoadingState message="Loading categories..." />
        ) : categories.length === 0 ? (
          <EmptyState
            icon={Tags}
            title="No categories found"
            description="Create your first product category to organize inventory."
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-50">
                <tr>
                  <th className="th">Category</th>
                  <th className="th">Description</th>
                  <th className="th text-right">Active Products</th>
                  <th className="th text-right">Units in Stock</th>
                  <th className="th">Updated</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {categories.map((cat) => (
                  <tr key={cat.category_id} className="hover:bg-slate-50/70">
                    <td className="td font-medium text-slate-900">{cat.category_name}</td>
                    <td className="td text-slate-500">{cat.description || '—'}</td>
                    <td className="td text-right font-medium">{formatNumber(cat.product_count)}</td>
                    <td className="td text-right font-medium">{formatNumber(cat.total_units_in_stock)}</td>
                    <td className="td text-xs text-slate-500">{formatDate(cat.updated_at)}</td>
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
        title="Add Category"
        size="sm"
        footer={
          <>
            <button type="button" className="btn-secondary" onClick={() => setModalOpen(false)} disabled={submitting}>
              Cancel
            </button>
            <button type="submit" form="category-form" className="btn-primary" disabled={submitting}>
              {submitting ? 'Creating...' : 'Create Category'}
            </button>
          </>
        }
      >
        <form id="category-form" onSubmit={handleSubmit} className="space-y-4">
          {formError && <Alert type="error">{formError}</Alert>}
          <div>
            <label className="label" htmlFor="category_name">
              Category Name *
            </label>
            <input
              id="category_name"
              className="input"
              value={form.category_name}
              onChange={(e) => setForm((p) => ({ ...p, category_name: e.target.value }))}
              placeholder="e.g., Monitors & Displays"
              minLength={2}
              maxLength={100}
              required
            />
          </div>
          <div>
            <label className="label" htmlFor="category_desc">
              Description
            </label>
            <textarea
              id="category_desc"
              rows={3}
              className="input"
              value={form.description}
              onChange={(e) => setForm((p) => ({ ...p, description: e.target.value }))}
              placeholder="Optional description"
              maxLength={255}
            />
          </div>
        </form>
      </Modal>
    </div>
  );
}
