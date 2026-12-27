import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ArrowLeftRight, RefreshCw } from 'lucide-react';
import { getProducts, getProductById } from '../services/productService';
import PageHeader from '../components/common/PageHeader';
import LoadingState from '../components/common/LoadingState';
import EmptyState from '../components/common/EmptyState';
import StatusBadge from '../components/common/StatusBadge';
import Alert from '../components/common/Alert';
import { getErrorMessage } from '../utils/errors';
import { formatDateTime, formatNumber } from '../utils/format';

const MOVEMENT_TYPES = ['OPENING', 'PURCHASE', 'SALE', 'ADJUSTMENT', 'RETURN'];

export default function StockMovementsPage() {
  const [searchParams, setSearchParams] = useSearchParams();
  const [products, setProducts] = useState([]);
  const [selectedId, setSelectedId] = useState(searchParams.get('product_id') || '');
  const [typeFilter, setTypeFilter] = useState('');

  const [productDetail, setProductDetail] = useState(null);
  const [loadingProducts, setLoadingProducts] = useState(true);
  const [loadingLedger, setLoadingLedger] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    setLoadingProducts(true);
    getProducts({ limit: 100, page: 1 })
      .then(({ items }) => {
        const list = Array.isArray(items) ? items : [];
        setProducts(list);
        if (!selectedId && list.length > 0) {
          setSelectedId(String(list[0].product_id));
        }
      })
      .catch((err) => setError(getErrorMessage(err)))
      .finally(() => setLoadingProducts(false));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const loadLedger = useCallback(async (id) => {
    if (!id) {
      setProductDetail(null);
      return;
    }
    setLoadingLedger(true);
    setError('');
    try {
      const data = await getProductById(id);
      setProductDetail(data);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoadingLedger(false);
    }
  }, []);

  useEffect(() => {
    if (selectedId) {
      setSearchParams({ product_id: selectedId }, { replace: true });
      loadLedger(selectedId);
    }
  }, [selectedId, loadLedger, setSearchParams]);

  const movements = useMemo(() => {
    const raw = productDetail?.recent_movements || [];
    if (!typeFilter) return raw;
    return raw.filter((m) => m.movement_type === typeFilter);
  }, [productDetail, typeFilter]);

  return (
    <div>
      <PageHeader
        title="Stock Movements"
        description="Inspect the immutable inventory ledger (qty_before → qty_after) recorded by database triggers."
        actions={
          <button
            type="button"
            className="btn-secondary"
            onClick={() => loadLedger(selectedId)}
            disabled={loadingLedger || !selectedId}
          >
            <RefreshCw className={`h-4 w-4 ${loadingLedger ? 'animate-spin' : ''}`} />
            Refresh
          </button>
        }
      />

      <Alert type="info" className="mb-4">
        The existing REST API exposes the latest <strong>20 stock movements per product</strong> via{' '}
        <code>GET /api/products/:id</code>. A global cross-product ledger endpoint is not yet exposed on the backend.
      </Alert>

      <div className="card mb-4 grid grid-cols-1 gap-3 p-4 sm:grid-cols-2 lg:grid-cols-3">
        <div className="lg:col-span-2">
          <label className="label" htmlFor="movement_product">Select Product</label>
          <select
            id="movement_product"
            className="input"
            value={selectedId}
            onChange={(e) => setSelectedId(e.target.value)}
            disabled={loadingProducts}
          >
            <option value="">Choose a product...</option>
            {products.map((p) => (
              <option key={p.product_id} value={p.product_id}>
                {p.sku} — {p.product_name} (Stock: {p.stock_qty})
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="label" htmlFor="movement_type">Movement Type</label>
          <select
            id="movement_type"
            className="input"
            value={typeFilter}
            onChange={(e) => setTypeFilter(e.target.value)}
          >
            <option value="">All Types</option>
            {MOVEMENT_TYPES.map((t) => (
              <option key={t} value={t}>
                {t}
              </option>
            ))}
          </select>
        </div>
      </div>

      {error && (
        <Alert type="error" className="mb-4">
          {error}
        </Alert>
      )}

      {productDetail && (
        <div className="card mb-4 flex flex-wrap items-center justify-between gap-4 p-4">
          <div>
            <Link
              to={`/products/${productDetail.product_id}`}
              className="text-base font-semibold text-slate-900 hover:text-brand-600"
            >
              {productDetail.product_name}
            </Link>
            <p className="text-xs text-slate-500">
              SKU: <span className="font-mono">{productDetail.sku}</span> · Category: {productDetail.category_name}
            </p>
          </div>
          <div className="flex items-center gap-6 text-sm">
            <div>
              <p className="text-xs text-slate-400">Current Stock</p>
              <p className="font-semibold text-slate-900">
                {formatNumber(productDetail.stock_qty)} {productDetail.unit}
              </p>
            </div>
            <div>
              <p className="text-xs text-slate-400">Reorder Level</p>
              <p className="font-semibold text-slate-900">{formatNumber(productDetail.reorder_level)}</p>
            </div>
          </div>
        </div>
      )}

      <div className="card overflow-hidden">
        {loadingProducts || loadingLedger ? (
          <LoadingState message="Loading stock movements..." />
        ) : !selectedId ? (
          <EmptyState icon={ArrowLeftRight} title="Select a product" description="Choose a product above to inspect its movement ledger." />
        ) : movements.length === 0 ? (
          <EmptyState
            icon={ArrowLeftRight}
            title="No matching movements"
            description={typeFilter ? 'No recent movements match the selected type.' : 'No stock movements recorded for this product yet.'}
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-50">
                <tr>
                  <th className="th">ID</th>
                  <th className="th">Timestamp</th>
                  <th className="th">Type</th>
                  <th className="th text-right">Qty Change</th>
                  <th className="th text-right">Before → After</th>
                  <th className="th">Reference</th>
                  <th className="th">Notes</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {movements.map((m) => (
                  <tr key={m.movement_id} className="hover:bg-slate-50/70">
                    <td className="td font-mono text-xs text-slate-400">#{m.movement_id}</td>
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
                    <td className="td text-xs text-slate-600">
                      {m.reference_type === 'SALE' && m.reference_id ? (
                        <Link to={`/sales/${m.reference_id}`} className="text-brand-600 hover:underline">
                          SALE #{m.reference_id}
                        </Link>
                      ) : (
                        `${m.reference_type} #${m.reference_id ?? '—'}`
                      )}
                    </td>
                    <td className="td text-xs text-slate-500">{m.notes || '—'}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
