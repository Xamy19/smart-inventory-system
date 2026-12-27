import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { ArrowLeft, Printer } from 'lucide-react';
import { getSaleById } from '../services/saleService';
import { useSettings } from '../hooks/useSettings';
import LoadingState from '../components/common/LoadingState';
import Alert from '../components/common/Alert';
import StatusBadge from '../components/common/StatusBadge';
import { getErrorMessage } from '../utils/errors';
import { formatDateTime, formatPaymentMethod } from '../utils/format';

export default function SaleDetailPage() {
  const { id } = useParams();
  const { formatMoney } = useSettings();
  const [sale, setSale] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    setLoading(true);
    setError('');
    getSaleById(id)
      .then(setSale)
      .catch((err) => setError(getErrorMessage(err)))
      .finally(() => setLoading(false));
  }, [id]);

  if (loading) return <LoadingState message="Loading invoice..." />;

  if (error || !sale) {
    return (
      <div className="space-y-4">
        <Link to="/sales" className="inline-flex items-center gap-1.5 text-sm font-medium text-brand-600 hover:text-brand-700">
          <ArrowLeft className="h-4 w-4" /> Back to Sales
        </Link>
        <Alert type="error">{error || 'Sale not found.'}</Alert>
      </div>
    );
  }

  return (
    <div>
      <div className="mb-4 flex items-center justify-between no-print">
        <Link to="/sales" className="inline-flex items-center gap-1.5 text-sm font-medium text-slate-500 hover:text-slate-800">
          <ArrowLeft className="h-4 w-4" /> Back to Sales
        </Link>
        <button type="button" className="btn-secondary" onClick={() => window.print()}>
          <Printer className="h-4 w-4" />
          Print Invoice
        </button>
      </div>

      <div className="card print-container p-6 sm:p-8">
        <div className="flex flex-col justify-between gap-4 border-b border-slate-200 pb-6 sm:flex-row sm:items-start">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-brand-600">Sales Invoice</p>
            <h1 className="mt-1 font-mono text-2xl font-semibold text-slate-900">{sale.invoice_number}</h1>
            <p className="mt-1 text-sm text-slate-500">Issued {formatDateTime(sale.sale_date)}</p>
          </div>
          <div className="sm:text-right">
            <StatusBadge status={sale.status} />
            <p className="mt-2 text-xs text-slate-500">Processed by {sale.created_by_name}</p>
            <p className="text-xs text-slate-500">Payment: {formatPaymentMethod(sale.payment_method)}</p>
          </div>
        </div>

        <div className="my-6 grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Billed To</p>
            <p className="mt-1 text-sm font-semibold text-slate-900">{sale.customer_name}</p>
            {sale.customer_phone && <p className="text-sm text-slate-500">{sale.customer_phone}</p>}
          </div>
          {sale.notes && (
            <div className="sm:text-right">
              <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Notes</p>
              <p className="mt-1 text-sm text-slate-600">{sale.notes}</p>
            </div>
          )}
        </div>

        <div className="overflow-x-auto rounded-lg border border-slate-200">
          <table className="w-full">
            <thead className="bg-slate-50">
              <tr>
                <th className="th">#</th>
                <th className="th">Product</th>
                <th className="th">SKU</th>
                <th className="th text-right">Qty</th>
                <th className="th text-right">Unit Price</th>
                <th className="th text-right">Line Total</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {(sale.items || []).map((item, index) => (
                <tr key={item.sale_item_id}>
                  <td className="td text-slate-400">{index + 1}</td>
                  <td className="td font-medium text-slate-900">
                    <Link to={`/products/${item.product_id}`} className="hover:text-brand-600">
                      {item.product_name}
                    </Link>
                  </td>
                  <td className="td font-mono text-xs text-slate-500">{item.sku}</td>
                  <td className="td text-right">{item.quantity}</td>
                  <td className="td text-right">{formatMoney(item.unit_price)}</td>
                  <td className="td text-right font-semibold text-slate-900">{formatMoney(item.line_total)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="mt-6 flex justify-end">
          <div className="w-full max-w-xs space-y-2 text-sm">
            <div className="flex justify-between text-slate-600">
              <span>Subtotal</span>
              <span className="font-medium text-slate-900">{formatMoney(sale.subtotal)}</span>
            </div>
            <div className="flex justify-between text-slate-600">
              <span>Discount</span>
              <span className="text-rose-600">-{formatMoney(sale.discount_amount)}</span>
            </div>
            <div className="flex justify-between text-slate-600">
              <span>Tax</span>
              <span>+{formatMoney(sale.tax_amount)}</span>
            </div>
            <div className="flex justify-between border-t border-slate-200 pt-2 text-base font-semibold text-slate-900">
              <span>Grand Total</span>
              <span>{formatMoney(sale.total_amount)}</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
