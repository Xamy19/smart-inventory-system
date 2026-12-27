import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { Plus, Trash2, Eye, ReceiptText, RefreshCw, CheckCircle2 } from 'lucide-react';
import { getSales, createSale } from '../services/saleService';
import { getCustomers } from '../services/customerService';
import { getProducts } from '../services/productService';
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
import { formatDateTime, formatNumber, formatPaymentMethod } from '../utils/format';

export default function SalesPage() {
  const { formatMoney, pageSize } = useSettings();
  const toast = useToast();
  const location = useLocation();
  const navigate = useNavigate();

  const [sales, setSales] = useState([]);
  const [meta, setMeta] = useState(null);
  const [customers, setCustomers] = useState([]);
  const [products, setProducts] = useState([]);

  const [customerFilter, setCustomerFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [page, setPage] = useState(1);

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  // New Sale Modal
  const [createOpen, setCreateOpen] = useState(false);
  const [customerId, setCustomerId] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('CASH');
  const [discountAmount, setDiscountAmount] = useState('0');
  const [taxAmount, setTaxAmount] = useState('0');
  const [notes, setNotes] = useState('');
  const [lines, setLines] = useState([{ product_id: '', quantity: '1', unit_price: '' }]);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState('');

  // Confirmation Receipt
  const [receipt, setReceipt] = useState(null);

  const loadLookups = useCallback(async () => {
    try {
      const [cuData, prodData] = await Promise.all([
        getCustomers(),
        getProducts({ is_active: '1', limit: 100, page: 1 }),
      ]);
      setCustomers(Array.isArray(cuData) ? cuData : []);
      setProducts(prodData?.items || []);
    } catch {
      // Handled when opening modal
    }
  }, []);

  const loadSales = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const { items, meta: pageMeta } = await getSales({
        customer_id: customerFilter,
        status: statusFilter,
        start_date: startDate,
        end_date: endDate,
        page,
        limit: pageSize,
      });
      setSales(Array.isArray(items) ? items : []);
      setMeta(pageMeta || null);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [customerFilter, statusFilter, startDate, endDate, page, pageSize]);

  useEffect(() => {
    loadLookups();
  }, [loadLookups]);

  useEffect(() => {
    loadSales();
  }, [loadSales]);

  const openCreateModal = useCallback(() => {
    setFormError('');
    setCustomerId('');
    setPaymentMethod('CASH');
    setDiscountAmount('0');
    setTaxAmount('0');
    setNotes('');
    setLines([{ product_id: '', quantity: '1', unit_price: '' }]);
    setCreateOpen(true);
  }, []);

  useEffect(() => {
    if (location.state?.openNew) {
      openCreateModal();
      navigate('/sales', { replace: true, state: {} });
    }
  }, [location.state, openCreateModal, navigate]);

  const updateLine = (idx, field, value) => {
    setLines((prev) =>
      prev.map((line, i) => {
        if (i !== idx) return line;
        if (field === 'product_id') {
          const prod = products.find((p) => String(p.product_id) === String(value));
          return {
            ...line,
            product_id: value,
            unit_price: prod ? String(prod.selling_price) : '',
          };
        }
        return { ...line, [field]: value };
      })
    );
  };

  const addLine = () => setLines((prev) => [...prev, { product_id: '', quantity: '1', unit_price: '' }]);
  const removeLine = (idx) => setLines((prev) => prev.filter((_, i) => i !== idx));

  const subtotal = useMemo(
    () =>
      lines.reduce((sum, l) => {
        const qty = Number(l.quantity || 0);
        const price = Number(l.unit_price || 0);
        return sum + (Number.isFinite(qty * price) ? qty * price : 0);
      }, 0),
    [lines]
  );

  const discountNum = Number(discountAmount || 0);
  const taxNum = Number(taxAmount || 0);
  const grandTotal = Math.max(subtotal - discountNum + taxNum, 0);
  const discountExceedsSubtotal = discountNum > subtotal && subtotal > 0;

  const handleSubmit = async (e) => {
    e.preventDefault();
    setFormError('');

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
      const prod = products.find((p) => String(p.product_id) === String(line.product_id));
      if (!Number.isInteger(qty) || qty <= 0) {
        setFormError('Quantities must be positive whole numbers.');
        return;
      }
      if (prod && qty > prod.stock_qty) {
        setFormError(`Insufficient stock for "${prod.product_name}": available ${prod.stock_qty}, requested ${qty}.`);
        return;
      }
      const item = { product_id: Number(line.product_id), quantity: qty };
      if (line.unit_price !== '') item.unit_price = Number(line.unit_price);
      cleaned.push(item);
    }

    if (discountNum > subtotal) {
      setFormError('Discount amount cannot exceed subtotal.');
      return;
    }

    setSubmitting(true);
    try {
      const created = await createSale({
        customer_id: customerId ? Number(customerId) : null,
        payment_method: paymentMethod,
        discount_amount: discountNum,
        tax_amount: taxNum,
        notes: notes.trim() || null,
        items: cleaned,
      });
      toast.success(`Sale ${created.invoice_number} completed!`);
      setCreateOpen(false);
      setReceipt(created);
      setPage(1);
      await Promise.all([loadSales(), loadLookups()]);
    } catch (err) {
      setFormError(getErrorMessage(err));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div>
      <PageHeader
        title="Sales"
        description="Process customer invoices and inspect completed sales history."
        actions={
          <>
            <button type="button" className="btn-secondary" onClick={loadSales} disabled={loading}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            <button type="button" className="btn-primary" onClick={openCreateModal}>
              <Plus className="h-4 w-4" />
              New Sale
            </button>
          </>
        }
      />

      <div className="card mb-4 grid grid-cols-1 gap-3 p-4 sm:grid-cols-2 lg:grid-cols-4">
        <select
          className="input"
          value={customerFilter}
          onChange={(e) => { setCustomerFilter(e.target.value); setPage(1); }}
          aria-label="Filter by customer"
        >
          <option value="">All Customers</option>
          {customers.map((cu) => (
            <option key={cu.customer_id} value={cu.customer_id}>
              {cu.full_name}
            </option>
          ))}
        </select>
        <select
          className="input"
          value={statusFilter}
          onChange={(e) => { setStatusFilter(e.target.value); setPage(1); }}
          aria-label="Filter by status"
        >
          <option value="">All Statuses</option>
          <option value="COMPLETED">Completed</option>
          <option value="CANCELLED">Cancelled</option>
          <option value="REFUNDED">Refunded</option>
        </select>
        <input
          type="date"
          className="input"
          value={startDate}
          onChange={(e) => { setStartDate(e.target.value); setPage(1); }}
          aria-label="Start date"
        />
        <input
          type="date"
          className="input"
          value={endDate}
          onChange={(e) => { setEndDate(e.target.value); setPage(1); }}
          aria-label="End date"
        />
      </div>

      {error && (
        <Alert type="error" className="mb-4">
          {error}
        </Alert>
      )}

      <div className="card overflow-hidden">
        {loading ? (
          <LoadingState message="Loading sales invoices..." />
        ) : sales.length === 0 ? (
          <EmptyState
            icon={ReceiptText}
            title="No sales found"
            description="No invoices match your filters. Click New Sale to record a transaction."
          />
        ) : (
          <>
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead className="bg-slate-50">
                  <tr>
                    <th className="th">Invoice #</th>
                    <th className="th">Customer</th>
                    <th className="th">Date</th>
                    <th className="th">Payment</th>
                    <th className="th text-right">Items / Units</th>
                    <th className="th text-right">Total</th>
                    <th className="th">Status</th>
                    <th className="th text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {sales.map((sale) => (
                    <tr key={sale.sale_id} className="hover:bg-slate-50/70">
                      <td className="td">
                        <Link
                          to={`/sales/${sale.sale_id}`}
                          className="font-mono text-xs font-medium text-brand-600 hover:underline"
                        >
                          {sale.invoice_number}
                        </Link>
                      </td>
                      <td className="td font-medium text-slate-800">{sale.customer_name}</td>
                      <td className="td whitespace-nowrap text-xs text-slate-500">{formatDateTime(sale.sale_date)}</td>
                      <td className="td text-xs text-slate-600">{formatPaymentMethod(sale.payment_method)}</td>
                      <td className="td text-right text-slate-600">
                        {formatNumber(sale.item_count)} / {formatNumber(sale.total_units)}
                      </td>
                      <td className="td text-right font-semibold text-slate-900">{formatMoney(sale.total_amount)}</td>
                      <td className="td">
                        <StatusBadge status={sale.status} />
                      </td>
                      <td className="td text-right">
                        <Link
                          to={`/sales/${sale.sale_id}`}
                          className="inline-flex items-center gap-1 rounded-lg px-2 py-1 text-xs font-medium text-brand-600 hover:bg-brand-50"
                        >
                          <Eye className="h-3.5 w-3.5" /> View
                        </Link>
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

      {/* Create Sale Modal */}
      <Modal
        open={createOpen}
        onClose={submitting ? undefined : () => setCreateOpen(false)}
        title="New Sale Invoice"
        subtitle="Calls complete_sale stored procedure with row locking and atomic stock deduction."
        size="xl"
        footer={
          <>
            <button type="button" className="btn-secondary" onClick={() => setCreateOpen(false)} disabled={submitting}>
              Cancel
            </button>
            <button type="submit" form="sale-form" className="btn-primary" disabled={submitting || discountExceedsSubtotal}>
              {submitting ? 'Processing Sale...' : `Complete Sale (${formatMoney(grandTotal)})`}
            </button>
          </>
        }
      >
        <form id="sale-form" onSubmit={handleSubmit} className="space-y-5">
          {formError && <Alert type="error">{formError}</Alert>}

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label className="label" htmlFor="sale_customer">Customer</label>
              <select
                id="sale_customer"
                className="input"
                value={customerId}
                onChange={(e) => setCustomerId(e.target.value)}
              >
                <option value="">Walk-in Customer</option>
                {customers.map((cu) => (
                  <option key={cu.customer_id} value={cu.customer_id}>
                    {cu.full_name} ({cu.phone})
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="label" htmlFor="sale_payment">Payment Method *</label>
              <select
                id="sale_payment"
                className="input"
                value={paymentMethod}
                onChange={(e) => setPaymentMethod(e.target.value)}
              >
                <option value="CASH">Cash</option>
                <option value="CARD">Card</option>
                <option value="MOBILE_BANKING">Mobile Banking</option>
                <option value="BANK_TRANSFER">Bank Transfer</option>
              </select>
            </div>
          </div>

          <div>
            <div className="mb-2 flex items-center justify-between">
              <label className="label mb-0">Sale Line Items *</label>
              <button type="button" onClick={addLine} className="inline-flex items-center gap-1 text-xs font-medium text-brand-600 hover:text-brand-700">
                <Plus className="h-3.5 w-3.5" /> Add Product Row
              </button>
            </div>

            <div className="space-y-2.5">
              {lines.map((line, idx) => {
                const prod = products.find((p) => String(p.product_id) === String(line.product_id));
                const overStock = prod && Number(line.quantity || 0) > prod.stock_qty;
                const lineSubtotal = Number(line.quantity || 0) * Number(line.unit_price || 0);
                return (
                  <div
                    key={idx}
                    className={`rounded-lg border p-3 ${
                      overStock ? 'border-rose-300 bg-rose-50/40' : 'border-slate-200 bg-slate-50/60'
                    }`}
                  >
                    <div className="grid grid-cols-1 gap-2 sm:grid-cols-12 sm:items-end">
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
                            <option key={p.product_id} value={p.product_id} disabled={p.stock_qty === 0}>
                              {p.sku} — {p.product_name} (Avail: {p.stock_qty})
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
                        <label className="mb-1 block text-[11px] font-medium text-slate-500">Unit Price</label>
                        <input
                          type="number"
                          min="0"
                          step="0.01"
                          className="input bg-white"
                          value={line.unit_price}
                          onChange={(e) => updateLine(idx, 'unit_price', e.target.value)}
                          required
                        />
                      </div>
                      <div className="flex items-center justify-between sm:col-span-3 sm:justify-end sm:gap-3">
                        <div className="text-right">
                          <span className="block text-[10px] uppercase text-slate-400">Line Total</span>
                          <span className="text-sm font-semibold text-slate-900">{formatMoney(lineSubtotal)}</span>
                        </div>
                        <button
                          type="button"
                          onClick={() => removeLine(idx)}
                          disabled={lines.length === 1}
                          className="rounded-lg p-2 text-slate-400 hover:bg-rose-50 hover:text-rose-600 disabled:cursor-not-allowed disabled:opacity-40"
                          aria-label="Remove line"
                        >
                          <Trash2 className="h-4 w-4" />
                        </button>
                      </div>
                    </div>
                    {overStock && (
                      <p className="mt-1.5 text-xs font-medium text-rose-600">
                        Only {prod.stock_qty} unit(s) available in stock.
                      </p>
                    )}
                  </div>
                );
              })}
            </div>
          </div>

          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div className="space-y-3">
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="label" htmlFor="sale_discount">Discount</label>
                  <input
                    id="sale_discount"
                    type="number"
                    min="0"
                    step="0.01"
                    className="input"
                    value={discountAmount}
                    onChange={(e) => setDiscountAmount(e.target.value)}
                  />
                </div>
                <div>
                  <label className="label" htmlFor="sale_tax">Tax</label>
                  <input
                    id="sale_tax"
                    type="number"
                    min="0"
                    step="0.01"
                    className="input"
                    value={taxAmount}
                    onChange={(e) => setTaxAmount(e.target.value)}
                  />
                </div>
              </div>
              {discountExceedsSubtotal && (
                <Alert type="warning">Discount cannot exceed the subtotal ({formatMoney(subtotal)}).</Alert>
              )}
              <div>
                <label className="label" htmlFor="sale_notes">Notes</label>
                <input
                  id="sale_notes"
                  className="input"
                  value={notes}
                  onChange={(e) => setNotes(e.target.value)}
                  placeholder="Optional invoice note"
                  maxLength={255}
                />
              </div>
            </div>

            <div className="flex flex-col justify-center space-y-2 rounded-lg border border-slate-200 bg-slate-50 p-4 text-sm">
              <div className="flex justify-between text-slate-600">
                <span>Subtotal</span>
                <span className="font-medium text-slate-900">{formatMoney(subtotal)}</span>
              </div>
              <div className="flex justify-between text-slate-600">
                <span>Discount</span>
                <span className="text-rose-600">-{formatMoney(discountNum)}</span>
              </div>
              <div className="flex justify-between text-slate-600">
                <span>Tax</span>
                <span>+{formatMoney(taxNum)}</span>
              </div>
              <div className="flex justify-between border-t border-slate-200 pt-2 text-base font-semibold text-slate-900">
                <span>Grand Total</span>
                <span>{formatMoney(grandTotal)}</span>
              </div>
            </div>
          </div>
        </form>
      </Modal>

      {/* Sale Confirmation Modal */}
      <Modal
        open={Boolean(receipt)}
        onClose={() => setReceipt(null)}
        title="Sale Completed"
        size="lg"
        footer={
          <>
            {receipt && (
              <Link
                to={`/sales/${receipt.sale_id}`}
                className="btn-secondary"
                onClick={() => setReceipt(null)}
              >
                View Printable Invoice
              </Link>
            )}
            <button type="button" className="btn-primary" onClick={() => setReceipt(null)}>
              Done
            </button>
          </>
        }
      >
        {receipt && (
          <div className="space-y-4">
            <Alert type="success" title={`Invoice ${receipt.invoice_number} completed`}>
              <div className="flex items-center gap-1.5">
                <CheckCircle2 className="h-4 w-4" />
                Inventory deducted and <code>SALE</code> movement recorded atomically.
              </div>
            </Alert>
            <div className="grid grid-cols-2 gap-3 text-sm sm:grid-cols-3">
              <div>
                <p className="text-xs text-slate-500">Customer</p>
                <p className="font-medium text-slate-900">{receipt.customer_name}</p>
              </div>
              <div>
                <p className="text-xs text-slate-500">Payment</p>
                <p className="font-medium text-slate-900">{formatPaymentMethod(receipt.payment_method)}</p>
              </div>
              <div>
                <p className="text-xs text-slate-500">Grand Total</p>
                <p className="font-semibold text-slate-900">{formatMoney(receipt.total_amount)}</p>
              </div>
            </div>
            <div className="overflow-x-auto rounded-lg border border-slate-200">
              <table className="w-full">
                <thead className="bg-slate-50">
                  <tr>
                    <th className="th">Product</th>
                    <th className="th text-right">Qty</th>
                    <th className="th text-right">Unit Price</th>
                    <th className="th text-right">Line Total</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {(receipt.items || []).map((item) => (
                    <tr key={item.sale_item_id}>
                      <td className="td font-medium">{item.product_name} <span className="text-xs text-slate-400">({item.sku})</span></td>
                      <td className="td text-right">{item.quantity}</td>
                      <td className="td text-right">{formatMoney(item.unit_price)}</td>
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
