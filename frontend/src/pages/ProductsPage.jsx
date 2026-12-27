import { useCallback, useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { Plus, Search, Eye, Pencil, Trash2, Package, RefreshCw } from 'lucide-react';
import { getProducts, getProductById, deleteProduct } from '../services/productService';
import { getCategories } from '../services/categoryService';
import { getSuppliers } from '../services/supplierService';
import { useAuth } from '../hooks/useAuth';
import { useSettings } from '../hooks/useSettings';
import { useDebounce } from '../hooks/useDebounce';
import { useToast } from '../components/common/ToastProvider';
import PageHeader from '../components/common/PageHeader';
import LoadingState from '../components/common/LoadingState';
import EmptyState from '../components/common/EmptyState';
import Pagination from '../components/common/Pagination';
import StatusBadge from '../components/common/StatusBadge';
import Alert from '../components/common/Alert';
import ConfirmDialog from '../components/common/ConfirmDialog';
import ProductFormModal from '../components/forms/ProductFormModal';
import { getErrorMessage } from '../utils/errors';
import { formatNumber } from '../utils/format';

export default function ProductsPage() {
  const { isAdmin } = useAuth();
  const { formatMoney, pageSize } = useSettings();
  const toast = useToast();
  const [searchParams, setSearchParams] = useSearchParams();

  const [products, setProducts] = useState([]);
  const [meta, setMeta] = useState(null);
  const [categories, setCategories] = useState([]);
  const [suppliers, setSuppliers] = useState([]);

  const [search, setSearch] = useState(searchParams.get('search') || '');
  const [categoryId, setCategoryId] = useState(searchParams.get('category_id') || '');
  const [supplierId, setSupplierId] = useState(searchParams.get('supplier_id') || '');
  const [lowStockOnly, setLowStockOnly] = useState(searchParams.get('low_stock') === 'true');
  const [activeFilter, setActiveFilter] = useState(searchParams.get('is_active') ?? '1');
  const [page, setPage] = useState(Number(searchParams.get('page')) || 1);

  const debouncedSearch = useDebounce(search, 300);

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [editingProduct, setEditingProduct] = useState(null);
  const [loadingEdit, setLoadingEdit] = useState(false);

  const [deleteTarget, setDeleteTarget] = useState(null);
  const [deleting, setDeleting] = useState(false);

  useEffect(() => {
    Promise.all([getCategories(), getSuppliers()])
      .then(([cats, sups]) => {
        setCategories(Array.isArray(cats) ? cats : []);
        setSuppliers(Array.isArray(sups) ? sups : []);
      })
      .catch(() => {});
  }, []);

  const loadProducts = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const { items, meta: pageMeta } = await getProducts({
        search: debouncedSearch,
        category_id: categoryId,
        supplier_id: supplierId,
        low_stock: lowStockOnly ? 'true' : undefined,
        is_active: activeFilter,
        page,
        limit: pageSize,
      });
      setProducts(Array.isArray(items) ? items : []);
      setMeta(pageMeta || null);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [debouncedSearch, categoryId, supplierId, lowStockOnly, activeFilter, page, pageSize]);

  useEffect(() => {
    loadProducts();
  }, [loadProducts]);

  useEffect(() => {
    const next = {};
    if (debouncedSearch) next.search = debouncedSearch;
    if (categoryId) next.category_id = categoryId;
    if (supplierId) next.supplier_id = supplierId;
    if (lowStockOnly) next.low_stock = 'true';
    if (activeFilter !== '1') next.is_active = activeFilter;
    if (page > 1) next.page = String(page);
    setSearchParams(next, { replace: true });
  }, [debouncedSearch, categoryId, supplierId, lowStockOnly, activeFilter, page, setSearchParams]);

  const handleOpenAdd = () => {
    setEditingProduct(null);
    setModalOpen(true);
  };

  const handleOpenEdit = async (prod) => {
    setLoadingEdit(true);
    try {
      // Fetch full product record so description and latest stock_qty are populated
      const full = await getProductById(prod.product_id);
      setEditingProduct(full);
      setModalOpen(true);
    } catch (err) {
      toast.error(getErrorMessage(err));
    } finally {
      setLoadingEdit(false);
    }
  };

  const handleSaved = (_saved, mode) => {
    toast.success(`Product ${mode === 'created' ? 'created' : 'updated'} successfully.`);
    loadProducts();
  };

  const handleConfirmDelete = async () => {
    if (!deleteTarget) return;
    setDeleting(true);
    try {
      await deleteProduct(deleteTarget.product_id);
      toast.success(`Deleted "${deleteTarget.product_name}".`);
      setDeleteTarget(null);
      loadProducts();
    } catch (err) {
      toast.error(getErrorMessage(err));
      setDeleteTarget(null);
    } finally {
      setDeleting(false);
    }
  };

  const clearFilters = () => {
    setSearch('');
    setCategoryId('');
    setSupplierId('');
    setLowStockOnly(false);
    setActiveFilter('1');
    setPage(1);
  };

  return (
    <div>
      <PageHeader
        title="Products"
        description="Search, filter, and manage product catalog, pricing, and stock levels."
        actions={
          <>
            <button type="button" className="btn-secondary" onClick={loadProducts} disabled={loading}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            {isAdmin && (
              <button type="button" className="btn-primary" onClick={handleOpenAdd}>
                <Plus className="h-4 w-4" />
                Add Product
              </button>
            )}
          </>
        }
      />

      {/* Filters */}
      <div className="card mb-4 space-y-3 p-4">
        <div className="grid grid-cols-1 gap-3 md:grid-cols-12">
          <div className="relative md:col-span-4">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
            <input
              className="input pl-9"
              value={search}
              onChange={(e) => { setSearch(e.target.value); setPage(1); }}
              placeholder="Search by product name or SKU..."
            />
          </div>
          <div className="md:col-span-3">
            <select
              className="input"
              value={categoryId}
              onChange={(e) => { setCategoryId(e.target.value); setPage(1); }}
              aria-label="Filter by category"
            >
              <option value="">All Categories</option>
              {categories.map((cat) => (
                <option key={cat.category_id} value={cat.category_id}>
                  {cat.category_name}
                </option>
              ))}
            </select>
          </div>
          <div className="md:col-span-3">
            <select
              className="input"
              value={supplierId}
              onChange={(e) => { setSupplierId(e.target.value); setPage(1); }}
              aria-label="Filter by supplier"
            >
              <option value="">All Suppliers</option>
              {suppliers.map((sup) => (
                <option key={sup.supplier_id} value={sup.supplier_id}>
                  {sup.company_name}
                </option>
              ))}
            </select>
          </div>
          <div className="md:col-span-2">
            <select
              className="input"
              value={activeFilter}
              onChange={(e) => { setActiveFilter(e.target.value); setPage(1); }}
              aria-label="Filter by active status"
            >
              <option value="1">Active Only</option>
              <option value="0">Inactive Only</option>
              <option value="">All Statuses</option>
            </select>
          </div>
        </div>
        <div className="flex flex-wrap items-center justify-between gap-2">
          <label className="inline-flex cursor-pointer items-center gap-2 text-sm text-slate-700">
            <input
              type="checkbox"
              checked={lowStockOnly}
              onChange={(e) => { setLowStockOnly(e.target.checked); setPage(1); }}
              className="h-4 w-4 rounded border-slate-300 text-brand-600 focus:ring-brand-500"
            />
            Show low-stock &amp; out-of-stock only
          </label>
          <button type="button" onClick={clearFilters} className="text-xs font-medium text-brand-600 hover:text-brand-700">
            Reset filters
          </button>
        </div>
      </div>

      {error && (
        <Alert type="error" className="mb-4">
          {error}
        </Alert>
      )}

      <div className="card overflow-hidden">
        {loading ? (
          <LoadingState message="Loading products..." />
        ) : products.length === 0 ? (
          <EmptyState
            icon={Package}
            title="No products match your filters"
            description="Adjust your search criteria or add a new product to the catalog."
            action={
              <button type="button" className="btn-secondary" onClick={clearFilters}>
                Clear filters
              </button>
            }
          />
        ) : (
          <>
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead className="bg-slate-50">
                  <tr>
                    <th className="th">Product</th>
                    <th className="th">Category</th>
                    <th className="th text-right">Cost</th>
                    <th className="th text-right">Price</th>
                    <th className="th text-right">Margin</th>
                    <th className="th text-right">Stock</th>
                    <th className="th">Status</th>
                    <th className="th text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {products.map((prod) => (
                    <tr key={prod.product_id} className="hover:bg-slate-50/70">
                      <td className="td">
                        <Link
                          to={`/products/${prod.product_id}`}
                          className="font-medium text-slate-900 hover:text-brand-600"
                        >
                          {prod.product_name}
                        </Link>
                        <p className="text-xs text-slate-400">
                          <span className="font-mono">{prod.sku}</span>
                          {prod.supplier_name ? ` · ${prod.supplier_name}` : ''}
                        </p>
                      </td>
                      <td className="td text-slate-600">{prod.category_name}</td>
                      <td className="td text-right text-slate-600">{formatMoney(prod.cost_price)}</td>
                      <td className="td text-right font-medium text-slate-900">{formatMoney(prod.selling_price)}</td>
                      <td className="td text-right text-xs font-medium text-emerald-700">
                        {formatMoney(prod.unit_margin)}
                      </td>
                      <td className="td text-right">
                        <span className="font-semibold text-slate-900">{formatNumber(prod.stock_qty)}</span>
                        <span className="text-xs text-slate-400"> / {formatNumber(prod.reorder_level)} {prod.unit}</span>
                      </td>
                      <td className="td">
                        <div className="flex flex-col items-start gap-1">
                          <StatusBadge status={prod.stock_status} />
                          {!prod.is_active && <StatusBadge status="INACTIVE" />}
                        </div>
                      </td>
                      <td className="td">
                        <div className="flex items-center justify-end gap-1">
                          <Link
                            to={`/products/${prod.product_id}`}
                            className="rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 hover:text-brand-600"
                            title="View details & stock ledger"
                          >
                            <Eye className="h-4 w-4" />
                          </Link>
                          {isAdmin && (
                            <>
                              <button
                                type="button"
                                onClick={() => handleOpenEdit(prod)}
                                disabled={loadingEdit}
                                className="rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 hover:text-brand-600 disabled:opacity-50"
                                title="Edit product"
                              >
                                <Pencil className="h-4 w-4" />
                              </button>
                              <button
                                type="button"
                                onClick={() => setDeleteTarget(prod)}
                                className="rounded-lg p-1.5 text-slate-500 hover:bg-rose-50 hover:text-rose-600"
                                title="Delete product"
                              >
                                <Trash2 className="h-4 w-4" />
                              </button>
                            </>
                          )}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <Pagination meta={meta} onPageChange={setPage} />
          </>
        )}
      </div>

      <ProductFormModal
        open={modalOpen}
        onClose={() => setModalOpen(false)}
        product={editingProduct}
        categories={categories}
        suppliers={suppliers}
        onSaved={handleSaved}
      />

      <ConfirmDialog
        open={Boolean(deleteTarget)}
        title="Delete Product"
        message={
          deleteTarget
            ? `Are you sure you want to delete "${deleteTarget.product_name}" (${deleteTarget.sku})? Products referenced by sales, purchases, or stock movements cannot be deleted.`
            : ''
        }
        confirmLabel="Delete Product"
        loading={deleting}
        onConfirm={handleConfirmDelete}
        onCancel={() => setDeleteTarget(null)}
      />
    </div>
  );
}
