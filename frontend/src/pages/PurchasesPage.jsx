import { useCallback, useEffect, useMemo, useState } from 'react';
import { Plus, Trash2, ShoppingBag, RefreshCw, CheckCircle2 } from 'lucide-react';
import { getPurchases, createPurchase } from '../services/purchaseService';
import { getSuppliers } from '../services/supplierService';
import { getProducts } from '../services/productService';
import { useAuth } from '../hooks/useAuth';
import { useSettings } from '../hooks/useSettings';
import { useToast } from '../components/common/ToastProvider';
import PageHeader from '../components/common/PageHeader';
import LoadingState from '../components/common/LoadingState';
import EmptyState from '../components/common/EmptyState';
import Pagination from '../components/common/Pagination';
import StatusBadge from '../components/common/StatusBadge';
import Alert from '../components/common/Alert';
import Modal from '../components/common/Modal';
import { getErrorMessage } from '../utils/errors';
import { formatDateTime, formatNumber } from '../utils/format';

export default function PurchasesPage() {
  const { isAdmin } = useAuth();
  const { formatMoney, pageSize } = useSettings();
  const toast = useToast();

  const [purchases, setPurchases] = useState([]);
  const [meta, setMeta] = useState(null);
  const [suppliers, setSuppliers] = useState([]);
  const [products, setProducts] = useState([]);

  const [supplierFilter, setSupplierFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [page, setPage] = useState(1);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  // Create purchase modal state
  const [createOpen, setCreateOpen] = useState(false);
  const [supplierId, setSupplierId] = useState('');
  const [invoiceNumber, setInvoiceNumber] = useState('');
  const [notes, setNotes] = useState('');
  const [lines, setLines] = useState([{ product_id: '', quantity: '1', unit_cost: '' }]);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState('');

  // Newly created purchase confirmation receipt
  const [receipt, setReceipt] = useState(null);

  const loadLookups = useCallback(async () => {
    try {
      const [supData, prodData] = await Promise.all([
        getSuppliers(),
        getProducts({ is_active: '1', limit: 100, page: 1 }),
      ]);
      setSuppliers(Array.isArray(supData) ? supData : []);
      setProducts(prodData?.items || []);
    } catch {
      // Non-fatal here; surface errors in main view or form
    }
  }, []);

  const loadPurchases = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const { items, meta: pageMeta } = await getPurchases({
        supplier_id: supplierFilter,
        status: statusFilter,
        page,
        limit: pageSize,
      });
      setPurchases(Array.isArray(items) ? items : []);
      setMeta(pageMeta || null);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [supplierFilter, statusFilter, page, pageSize]);

  useEffect(() => {
    loadLookups();
  }, [loadLookups]);

  useEffect(() => {
    loadPurchases();
  }, [loadPurchases]);

  const openCreateModal = () => {
    setFormError('');
    setSupplierId(suppliers[0]?.supplier_id ? String(suppliers[0].supplier_id) : '');
    setInvoiceNumber('');
    setNotes('');
    setLines([{ product_id: '', quantity: '1', unit_cost: '' }]);
    setCreateOpen(true);
  };

  const updateLine = (idx, field, value) => {
    setLines((prev) =>
      prev.map((line, i) => {
        if (i !== idx) return line;
        if (field === 'product_id') {
          const prod = products.find((p) => String(p.product_id) === String(value));
          return {
            ...line,
            product_id: value,
            unit_cost: prod ? String(prod.cost_price) : line.unit_cost,
          };
        }
        return { ...line, [field]: value };
      })
    );
  };

  const addLine = () => setLines((prev) => [...prev, { product_id: '', quantity: '1', unit_cost: '' }]);
  const removeLine = (idx) => setLines((prev) => prev.filter((_, i) => i !== idx));

  const grandTotal = useMemo(
    () =>
      lines.reduce((sum, l) => {
        const qty = Number(l.quantity || 0);
        const cost = Number(l.unit_cost || 0);
        return sum + (Number.isFinite(qty * cost) ? qty * cost : 0);
      }, 0),
    [lines]
  );

  const handleSubmit = async (e) => {
    e.preventDefault();
    setFormError('');

    if (!supplierId) {
      setFormError('Please select a supplier.');
      return;
    }

    const cleaned = [];
    const seen = new Set();
    for (const line of lines) {
      if (!line.product_id) {
        setFormError('Every row must have a selected product.');
        return;
      }
      if (seen.has(line.product_id)) {
        setFormError('Duplicate product detected. Combine quantities into a single line.');
        return;
      }
      seen.add(line.product_id);
      const qty = Number(line.quantity);
      const cost = Number(line.unit_cost);
      if (!Number.isInteger(qty) || qty <= 0) {
        setFormError('Quantities must be positive whole numbers.');
        return;
      }
      if (!Number.isFinite(cost) || cost < 0) {
        setFormError('Unit cost must be a non-negative number.');
        return;
      }
      cleaned.push({ product_id: Number(line.product_id), quantity: qty, unit_cost: cost });
    }

    setSubmitting(true);
    try {
      const payload = {
        supplier_id: Number(supplierId),
        notes: notes.trim() || null,
        items: cleaned,
      };
      if (invoiceNumber.trim()) payload.invoice_number = invoiceNumber.trim();

      const created = await createPurchase(payload);
      toast.success(`Purchase ${created.invoice_number} completed. Stock updated.`);
      setCreateOpen(false);
      setReceipt(created);
      setPage(1);
      await Promise.all([loadPurchases(), loadLookups()]);
    } catch (err) {
      setFormError(getErrorMessage(err));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div>
      <PageHeader
        title="Purchases"
        description="Supplier purchase orders and atomic stock replenishment history."
        actions={
          <>
            <button type="button" className="btn-secondary" onClick={loadPurchases} disabled={loading}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            {isAdmin && (
              <button type="button" className="btn-primary" onClick={openCreateModal}>
                <Plus className="h-4 w-4" />
                New Purchase
              </button>
            )}
          </>
        }
      />

      <div className="card mb-4 flex flex-wrap items-center gap-3 p-4">
        <select
          className="input sm:w-56"
          value={supplierFilter}
          onChange={(e) => { setSupplierFilter(e.target.value); setPage(1); }}
          aria-label="Filter by supplier"
        >
          <option value="">All Suppliers</option>
          {suppliers.map((sup) => (
            <option key={sup.supplier_id} value={sup.supplier_id}>
              {sup.company_name}
            </option>
          ))}
        </select>
        <select
          className="input sm:w-44"
          value={statusFilter}
          onChange={(e) => { setStatusFilter(e.target.value); setPage(1); }}
          aria-label="Filter by status"
        >
          <option value="">All Statuses</option>
          <option value="COMPLETED">Completed</option>
          <option value="PENDING">Pending</option>
          <option value="CANCELLED">Cancelled</option>
        </select>
      </div>

      {error && (
        <Alert type="error" className="mb-4">
          {error}
        </Alert>
      )}

      <div className="card overflow-hidden">
        {loading ? (
          <LoadingState message="Loading purchase orders..." />
        ) : purchases.length === 0 ? (
          <EmptyState
            icon={ShoppingBag}
            title="No purchases found"
            description="No purchase orders match the selected filters."
          />
        ) : (
          <>
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead className="bg-slate-50">
                  <tr>
                    <th className="th">Invoice #</th>
                    <th className="th">Supplier</th>
                    <th className="th">Date</th>
                    <th className="th">Recorded By</th>
                    <th className="th text-right">Items / Units</th>
                    <th className="th text-right">Total Amount</th>
                    <th className="th">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {purchases.map((pu) => (
                    <tr key={pu.purchase_id} className="hover:bg-slate-50/70">
                      <td className="td">
                        <span className="font-mono text-xs font-medium text-slate-900">{pu.invoice_number}</span>
                        {pu.notes && <p className="mt-0.5 max-w-[200px] truncate text-xs text-slate-400">{pu.notes}</p>}
                      </td>
                      <td className="td font-medium text-slate-800">{pu.supplier_name}</td>
                      <td className="td whitespace-nowrap text-xs text-slate-500">{formatDateTime(pu.purchase_date)}</td>
                      <td className="td text-slate-600">{pu.created_by_name}</td>
                      <td className="td text-right text-slate-600">
                        {formatNumber(pu.item_count)} / {formatNumber(pu.total_units)}
                      </td>
                      <td className="td text-right font-semibold text-slate-900">{formatMoney(pu.total_amount)}</td>
                      <td className="td">
                        <StatusBadge status={pu.status} />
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

      {/* Create Purchase Modal (Admin Only) */}
      <Modal
        open={createOpen}
        onClose={submitting ? undefined : () => setCreateOpen(false)}
        title="New Purchase Order"
        subtitle="Calls complete_purchase stored procedure atomically (stock updates via triggers)."
        size="xl"
        footer={
          <>
            <button type="button" className="btn-secondary" onClick={() => setCreateOpen(false)} disabled={submitting}>
              Cancel
            </button>
            <button type="submit" form="purchase-form" className="btn-primary" disabled={submitting}>
              {submitting ? 'Submitting...' : `Complete Purchase (${formatMoney(grandTotal)})`}
            </button>
          </>
        }
      >
        <form id="purchase-form" onSubmit={handleSubmit} className="space-y-5">
          {formError && <Alert type="error">{formError}</Alert>}

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label" htmlFor="pu_supplier">Supplier *</label>
              <select
                id="pu_supplier"
                className="input"
                value={supplierId}
                onChange={(e) => setSupplierId(e.target.value)}
                required
              >
                <option value="">Select supplier...</option>
                {suppliers.filter((s) => s.is_active).map((sup) => (
                  <option key={sup.supplier_id} value={sup.supplier_id}>
                    {sup.company_name}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="label" htmlFor="pu_invoice">Invoice Number (optional)</label>
              <input
                id="pu_invoice"
                className="input"
                value={invoiceNumber}
                onChange={(e) => setInvoiceNumber(e.target.value)}
                placeholder="Auto-generated if left blank (PO-...)"
                minLength={3}
                maxLength={50}
              />
            </div>
          </div>

          <div>
            <div className="mb-2 flex items-center justify-between">
              <label className="label mb-0">Purchase Line Items *</label>
              <button type="button" onClick={addLine} className="inline-flex items-center gap-1 text-xs font-medium text-brand-600 hover:text-brand-700">
                <Plus className="h-3.5 w-3.5" /> Add Product Row
              </button>
            </div>

            <div className="space-y-2.5">
              {lines.map((line, idx) => {
                const subtotal = Number(line.quantity || 0) * Number(line.unit_cost || 0);
                return (
                  <div key={idx} className="grid grid-cols-1 gap-2 rounded-lg border border-slate-200 bg-slate-50/60 p-3 sm:grid-cols-12 sm:items-end">
                    <div className="sm:col-span-5">
                      <label className="mb-1 block text-[11px] font-medium text-slate-500">Product</label>
                      <select
                        className="input bg-white"
                        value={line.product_id}
                        onChange={(e) => updateLine(idx, 'product_id', e.target.value)}
                        required
                      >
                        <option value="">Select product...</option>
                        {products.map((p) => (
                          <option key={p.product_id} value={p.product_id}>
                            {p.sku} — {p.product_name} (Stock: {p.stock_qty})
                          </option>
                        ))}
                      </select>
                    </div>
                    <div className="sm:col-span-2">
                      <label className="mb-1 block text-[11px] font-medium text-slate-500">Qty</label>
                      <input
                        type="number"
                        min="1"
                        step="1"
                        className="input bg-white"
                        value={line.quantity}
                        onChange={(e) => updateLine(idx, 'quantity', e.target.value)}
                        required
                      />
                    </div>
                    <div className="sm:col-span-2">
                      <label className="mb-1 block text-[11px] font-medium text-slate-500">Unit Cost</label>
                      <input
                        type="number"
                        min="0"
                        step="0.01"
                        className="input bg-white"
                        value={line.unit_cost}
                        onChange={(e) => updateLine(idx, 'unit_cost', e.target.value)}
                        required
                      />
                    </div>
                    <div className="flex items-center justify-between sm:col-span-3 sm:justify-end sm:gap-3">
                      <div className="text-right">
                        <span className="block text-[10px] uppercase text-slate-400">Subtotal</span>
                        <span className="text-sm font-semibold text-slate-900">{formatMoney(subtotal)}</span>
                      </div>
                      <button
                        type="button"
                        onClick={() => removeLine(idx)}
                        disabled={lines.length === 1}
                        className="rounded-lg p-2 text-slate-400 hover:bg-rose-50 hover:text-rose-600 disabled:cursor-not-allowed disabled:opacity-40"
                        aria-label="Remove row"
                      >
                        <Trash2 className="h-4 w-4" />
                      </button>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label" htmlFor="pu_notes">Notes</label>
              <input
                id="pu_notes"
                className="input"
                value={notes}
                onChange={(e) => setNotes(e.target.value)}
                placeholder="e.g., Quarterly restock"
                maxLength={255}
              />
            </div>
            <div className="flex items-center justify-between rounded-lg border border-slate-200 bg-slate-50 px-4 py-3">
              <span className="text-sm font-medium text-slate-600">Purchase Grand Total</span>
              <span className="text-xl font-semibold text-slate-900">{formatMoney(grandTotal)}</span>
            </div>
          </div>
        </form>
      </Modal>

      {/* Transaction Confirmation Modal */}
      <Modal
        open={Boolean(receipt)}
        onClose={() => setReceipt(null)}
        title="Purchase Completed"
        size="lg"
        footer={
          <button type="button" className="btn-primary" onClick={() => setReceipt(null)}>
            Done
          </button>
        }
      >
        {receipt && (
          <div className="space-y-4">
            <Alert type="success" title={`Invoice ${receipt.invoice_number} recorded`}>
              <div className="flex items-center gap-1.5">
                <CheckCircle2 className="h-4 w-4" />
                Stock quantities and <code>PURCHASE</code> ledger entries have been updated atomically.
              </div>
            </Alert>
            <div className="grid grid-cols-2 gap-3 text-sm sm:grid-cols-3">
              <div>
                <p className="text-xs text-slate-500">Supplier</p>
                <p className="font-medium text-slate-900">{receipt.supplier_name}</p>
              </div>
              <div>
                <p className="text-xs text-slate-500">Date</p>
                <p className="font-medium text-slate-900">{formatDateTime(receipt.purchase_date)}</p>
              </div>
              <div>
                <p className="text-xs text-slate-500">Total Amount</p>
                <p className="font-semibold text-slate-900">{formatMoney(receipt.total_amount)}</p>
              </div>
            </div>
            <div className="overflow-x-auto rounded-lg border border-slate-200">
              <table className="w-full">
                <thead className="bg-slate-50">
                  <tr>
                    <th className="th">Product</th>
                    <th className="th text-right">Qty</th>
                    <th className="th text-right">Unit Cost</th>
                    <th className="th text-right">Line Total</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {(receipt.items || []).map((item) => (
                    <tr key={item.purchase_item_id}>
                      <td className="td font-medium">{item.product_name} <span className="text-xs text-slate-400">({item.sku})</span></td>
                      <td className="td text-right">{item.quantity}</td>
                      <td className="td text-right">{formatMoney(item.unit_cost)}</td>
                      <td className="td text-right font-semibold">{formatMoney(item.line_total)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}
      </Modal>
    </div>
  );
}
