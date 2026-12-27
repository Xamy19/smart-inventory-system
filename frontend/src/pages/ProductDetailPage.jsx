import { useCallback, useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { ArrowLeft, Pencil, Trash2, ArrowLeftRight } from 'lucide-react';
import { getProductById, deleteProduct } from '../services/productService';
import { getCategories } from '../services/categoryService';
import { getSuppliers } from '../services/supplierService';
import { useAuth } from '../hooks/useAuth';
import { useSettings } from '../hooks/useSettings';
import { useToast } from '../components/common/ToastProvider';
import PageHeader from '../components/common/PageHeader';
import LoadingState from '../components/common/LoadingState';
import Alert from '../components/common/Alert';
import StatusBadge from '../components/common/StatusBadge';
import EmptyState from '../components/common/EmptyState';
import ConfirmDialog from '../components/common/ConfirmDialog';
import ProductFormModal from '../components/forms/ProductFormModal';
import { getErrorMessage } from '../utils/errors';
import { formatDateTime, formatNumber } from '../utils/format';

export default function ProductDetailPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { isAdmin } = useAuth();
  const { formatMoney } = useSettings();
  const toast = useToast();

  const [product, setProduct] = useState(null);
  const [categories, setCategories] = useState([]);
  const [suppliers, setSuppliers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [editOpen, setEditOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);
  const [deleting, setDeleting] = useState(false);

  const loadProduct = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const data = await getProductById(id);
      setProduct(data);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [id]);

  useEffect(() => {
    loadProduct();
    if (isAdmin) {
      Promise.all([getCategories(), getSuppliers()])
        .then(([cats, sups]) => {
          setCategories(Array.isArray(cats) ? cats : []);
          setSuppliers(Array.isArray(sups) ? sups : []);
        })
        .catch(() => {});
    }
  }, [loadProduct, isAdmin]);

  const handleDelete = async () => {
    setDeleting(true);
    try {
      await deleteProduct(product.product_id);
      toast.success('Product deleted successfully.');
      navigate('/products', { replace: true });
    } catch (err) {
      toast.error(getErrorMessage(err));
      setDeleteOpen(false);
    } finally {
      setDeleting(false);
    }
  };

  if (loading) return <LoadingState message="Loading product details..." />;

  if (error || !product) {
    return (
      <div className="space-y-4">
        <Link to="/products" className="inline-flex items-center gap-1.5 text-sm font-medium text-brand-600 hover:text-brand-700">
          <ArrowLeft className="h-4 w-4" /> Back to Products
        </Link>
        <Alert type="error">{error || 'Product not found.'}</Alert>
      </div>
    );
  }

  const stockStatus =
    product.stock_qty === 0
      ? 'OUT_OF_STOCK'
      : product.stock_qty <= product.reorder_level
      ? 'LOW_STOCK'
      : 'IN_STOCK';
  const unitMargin = Number(product.selling_price) - Number(product.cost_price);
  const stockCostValue = Number(product.stock_qty) * Number(product.cost_price);
  const stockRetailValue = Number(product.stock_qty) * Number(product.selling_price);
  const movements = product.recent_movements || [];

  return (
    <div>
      <Link to="/products" className="mb-3 inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-800">
        <ArrowLeft className="h-4 w-4" /> Back to Products
      </Link>

      <PageHeader
        title={product.product_name}
        description={`SKU: ${product.sku} · ${product.category_name}`}
        actions={
          isAdmin && (
            <>
              <button type="button" className="btn-secondary" onClick={() => setEditOpen(true)}>
                <Pencil className="h-4 w-4" />
                Edit Product
              </button>
              <button type="button" className="btn-danger" onClick={() => setDeleteOpen(true)}>
                <Trash2 className="h-4 w-4" />
                Delete
              </button>
            </>
          )
        }
      />

      <div className="mb-6 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <div className="card p-4">
          <p className="text-xs font-medium uppercase tracking-wide text-slate-500">Current Stock</p>
          <p className="mt-2 text-2xl font-semibold text-slate-900">
            {formatNumber(product.stock_qty)} <span className="text-sm font-normal text-slate-500">{product.unit}</span>
          </p>
          <div className="mt-2 flex items-center gap-2">
            <StatusBadge status={stockStatus} />
            <span className="text-xs text-slate-400">Reorder: {formatNumber(product.reorder_level)}</span>
          </div>
        </div>
        <div className="card p-4">
          <p className="text-xs font-medium uppercase tracking-wide text-slate-500">Pricing</p>
          <p className="mt-2 text-2xl font-semibold text-slate-900">{formatMoney(product.selling_price)}</p>
          <p className="mt-1 text-xs text-slate-500">
            Cost: {formatMoney(product.cost_price)} · Margin:{' '}
            <span className={unitMargin >= 0 ? 'font-medium text-emerald-700' : 'font-medium text-rose-600'}>
              {formatMoney(unitMargin)}
            </span>
          </p>
        </div>
        <div className="card p-4">
          <p className="text-xs font-medium uppercase tracking-wide text-slate-500">Stock Value (Cost)</p>
          <p className="mt-2 text-2xl font-semibold text-slate-900">{formatMoney(stockCostValue)}</p>
          <p className="mt-1 text-xs text-slate-500">Retail value: {formatMoney(stockRetailValue)}</p>
        </div>
        <div className="card p-4">
          <p className="text-xs font-medium uppercase tracking-wide text-slate-500">Status &amp; Supplier</p>
          <div className="mt-2">
            <StatusBadge status={product.is_active ? 'ACTIVE' : 'INACTIVE'} />
          </div>
          <p className="mt-2 truncate text-xs text-slate-600">{product.supplier_name || 'No preferred supplier'}</p>
        </div>
      </div>

      {product.description && (
        <div className="card mb-6 p-5">
          <h2 className="text-sm font-semibold text-slate-900">Description</h2>
          <p className="mt-1.5 text-sm leading-relaxed text-slate-600">{product.description}</p>
        </div>
      )}

      {/* Recent Stock Movements */}
      <div className="card overflow-hidden">
        <div className="flex items-center justify-between border-b border-slate-200 px-5 py-4">
          <div>
            <h2 className="text-base font-semibold text-slate-900">Recent Stock Movements</h2>
            <p className="text-xs text-slate-500">Latest 20 immutable ledger entries for this product</p>
          </div>
          <Link
            to={`/stock-movements?product_id=${product.product_id}`}
            className="text-xs font-medium text-brand-600 hover:text-brand-700"
          >
            Open in Stock Movements
          </Link>
        </div>
        {movements.length === 0 ? (
          <EmptyState
            icon={ArrowLeftRight}
            title="No stock movements recorded"
            description="Movements appear automatically on opening stock, purchases, sales, and adjustments."
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-50">
                <tr>
                  <th className="th">Date</th>
                  <th className="th">Type</th>
                  <th className="th text-right">Change</th>
                  <th className="th text-right">Before → After</th>
                  <th className="th">Reference</th>
                  <th className="th">Notes</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {movements.map((m) => (
                  <tr key={m.movement_id} className="hover:bg-slate-50/70">
                    <td className="td whitespace-nowrap text-xs text-slate-500">{formatDateTime(m.created_at)}</td>
                    <td className="td">
                      <StatusBadge status={m.movement_type} />
                    </td>
                    <td
                      className={`td text-right font-semibold ${
                        m.quantity_change > 0 ? 'text-emerald-700' : 'text-rose-600'
                      }`}
                    >
                      {m.quantity_change > 0 ? `+${m.quantity_change}` : m.quantity_change}
                    </td>
                    <td className="td text-right font-mono text-xs text-slate-600">
                      {m.qty_before} → {m.qty_after}
                    </td>
                    <td className="td text-xs text-slate-500">
                      {m.reference_type} #{m.reference_id ?? '—'}
                    </td>
                    <td className="td text-xs text-slate-500">{m.notes || '—'}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      <ProductFormModal
        open={editOpen}
        onClose={() => setEditOpen(false)}
        product={product}
        categories={categories}
        suppliers={suppliers}
        onSaved={() => {
          toast.success('Product updated successfully.');
          loadProduct();
        }}
      />

      <ConfirmDialog
        open={deleteOpen}
        title="Delete Product"
        message={`Delete "${product.product_name}" (${product.sku})? Products referenced by historical invoices or movements cannot be deleted.`}
        confirmLabel="Delete Product"
        loading={deleting}
        onConfirm={handleDelete}
        onCancel={() => setDeleteOpen(false)}
      />
    </div>
  );
}
