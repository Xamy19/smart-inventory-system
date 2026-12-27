import { useCallback, useEffect, useState } from 'react';
import { Download, RefreshCw } from 'lucide-react';
import {
  ResponsiveContainer,
  BarChart,
  Bar,
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
} from 'recharts';
import { getDashboardSummary, getMonthlySales, getLowStockProducts } from '../services/dashboardService';
import { getSuppliers } from '../services/supplierService';
import { useSettings } from '../hooks/useSettings';
import PageHeader from '../components/common/PageHeader';
import LoadingState from '../components/common/LoadingState';
import EmptyState from '../components/common/EmptyState';
import StatusBadge from '../components/common/StatusBadge';
import Alert from '../components/common/Alert';
import { getErrorMessage } from '../utils/errors';
import { exportToCsv } from '../utils/csv';
import { formatMonthLabel, formatNumber } from '../utils/format';

export default function ReportsPage() {
  const { formatMoney } = useSettings();

  const [tab, setTab] = useState('sales');
  const [year, setYear] = useState('2026');
  const [threshold, setThreshold] = useState('');

  const [summary, setSummary] = useState(null);
  const [monthly, setMonthly] = useState([]);
  const [lowStock, setLowStock] = useState([]);
  const [suppliers, setSuppliers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const loadReports = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const [sumData, msData, lsData, supData] = await Promise.all([
        getDashboardSummary(),
        getMonthlySales(year === 'all' ? undefined : Number(year)),
        getLowStockProducts(threshold === '' ? undefined : Number(threshold)),
        getSuppliers(),
      ]);
      setSummary(sumData);
      setMonthly(Array.isArray(msData) ? msData : []);
      setLowStock(Array.isArray(lsData) ? lsData : []);
      setSuppliers(Array.isArray(supData) ? supData : []);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, [year, threshold]);

  useEffect(() => {
    loadReports();
  }, [loadReports]);

  const chartMonthly = monthly.map((m) => ({
    label: formatMonthLabel(m.sale_month),
    net_revenue: Number(m.net_revenue || 0),
    gross_subtotal: Number(m.gross_subtotal || 0),
    total_orders: Number(m.total_orders || 0),
  }));

  const handleExportMonthly = () => {
    exportToCsv(
      `monthly-sales-${year}.csv`,
      [
        { label: 'Month', key: 'sale_month' },
        { label: 'Orders', key: 'total_orders' },
        { label: 'Units Sold', key: 'total_units_sold' },
        { label: 'Gross Subtotal', key: 'gross_subtotal' },
        { label: 'Discounts', key: 'total_discounts' },
        { label: 'Tax', key: 'total_tax' },
        { label: 'Net Revenue', key: 'net_revenue' },
        { label: 'Avg Order Value', key: 'avg_order_value' },
      ],
      monthly
    );
  };

  const handleExportLowStock = () => {
    exportToCsv(
      'low-stock-report.csv',
      [
        { label: 'SKU', key: 'sku' },
        { label: 'Product', key: 'product_name' },
        { label: 'Category', key: 'category_name' },
        { label: 'Supplier', key: 'supplier_name' },
        { label: 'Stock Qty', key: 'stock_qty' },
        { label: 'Reorder Level', key: 'reorder_level' },
        { label: 'Shortage Qty', key: 'shortage_qty' },
        { label: 'Est. Restock Cost', key: 'estimated_restock_cost' },
        { label: 'Status', key: 'stock_status' },
      ],
      lowStock
    );
  };

  const handleExportSuppliers = () => {
    exportToCsv(
      'supplier-purchase-summary.csv',
      [
        { label: 'Company', key: 'company_name' },
        { label: 'City', key: 'city' },
        { label: 'Orders', key: 'total_purchase_orders' },
        { label: 'Units Supplied', key: 'total_units_supplied' },
        { label: 'Total Spend', key: 'total_spend' },
      ],
      suppliers
    );
  };

  const topProducts = summary?.top_selling_products || [];
  const totalRestockCost = lowStock.reduce((sum, i) => sum + Number(i.estimated_restock_cost || 0), 0);

  return (
    <div>
      <PageHeader
        title="Reports"
        description="Analytics powered directly by SQL views and stored procedures, with CSV export."
        actions={
          <button type="button" className="btn-secondary" onClick={loadReports} disabled={loading}>
            <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
            Refresh
          </button>
        }
      />

      {/* Tabs */}
      <div className="mb-5 flex flex-wrap gap-2 border-b border-slate-200 pb-3">
        {[
          { id: 'sales', label: 'Monthly Sales' },
          { id: 'restock', label: `Low Stock & Restock (${lowStock.length})` },
          { id: 'suppliers', label: 'Supplier Spend' },
          { id: 'top', label: 'Top-Selling Products' },
        ].map((t) => (
          <button
            key={t.id}
            type="button"
            onClick={() => setTab(t.id)}
            className={`rounded-lg px-3.5 py-2 text-sm font-medium transition-colors ${
              tab === t.id
                ? 'bg-brand-600 text-white'
                : 'bg-white text-slate-600 border border-slate-200 hover:bg-slate-50'
            }`}
          >
            {t.label}
          </button>
        ))}
      </div>

      {error && (
        <Alert type="error" className="mb-4">
          {error}
        </Alert>
      )}

      {loading ? (
        <LoadingState message="Generating reports..." />
      ) : (
        <>
          {tab === 'sales' && (
            <div className="space-y-6">
              <div className="card p-5">
                <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <h2 className="text-base font-semibold text-slate-900">Revenue &amp; Orders Trend</h2>
                    <p className="text-xs text-slate-500">Source: monthly_sales_report SQL view</p>
                  </div>
                  <div className="flex items-center gap-2">
                    <select className="input w-auto py-1.5 text-xs" value={year} onChange={(e) => setYear(e.target.value)}>
                      <option value="2026">2026</option>
                      <option value="2025">2025</option>
                      <option value="all">All Years</option>
                    </select>
                    <button type="button" className="btn-secondary py-1.5 text-xs" onClick={handleExportMonthly} disabled={monthly.length === 0}>
                      <Download className="h-3.5 w-3.5" /> Export CSV
                    </button>
                  </div>
                </div>

                {chartMonthly.length === 0 ? (
                  <EmptyState title="No sales data for this year" />
                ) : (
                  <div className="h-72 w-full">
                    <ResponsiveContainer width="100%" height="100%">
                      <LineChart data={chartMonthly} margin={{ top: 8, right: 16, left: 4, bottom: 0 }}>
                        <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" vertical={false} />
                        <XAxis dataKey="label" tick={{ fontSize: 12, fill: '#64748b' }} tickLine={false} />
                        <YAxis tick={{ fontSize: 12, fill: '#64748b' }} axisLine={false} tickLine={false} />
                        <Tooltip formatter={(val, name) => [name === 'Net Revenue' || name === 'Gross Subtotal' ? formatMoney(val) : val, name]} />
                        <Legend wrapperStyle={{ fontSize: '12px' }} />
                        <Line type="monotone" dataKey="net_revenue" name="Net Revenue" stroke="#4f46e5" strokeWidth={2.5} dot={{ r: 3 }} />
                        <Line type="monotone" dataKey="gross_subtotal" name="Gross Subtotal" stroke="#94a3b8" strokeWidth={2} strokeDasharray="4 4" dot={false} />
                      </LineChart>
                    </ResponsiveContainer>
                  </div>
                )}
              </div>

              <div className="card overflow-hidden">
                <div className="overflow-x-auto">
                  <table className="w-full">
                    <thead className="bg-slate-50">
                      <tr>
                        <th className="th">Month</th>
                        <th className="th text-right">Orders</th>
                        <th className="th text-right">Units Sold</th>
                        <th className="th text-right">Gross Subtotal</th>
                        <th className="th text-right">Discounts</th>
                        <th className="th text-right">Tax</th>
                        <th className="th text-right">Net Revenue</th>
                        <th className="th text-right">Avg Order</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-100">
                      {monthly.map((row) => (
                        <tr key={row.sale_month} className="hover:bg-slate-50/70">
                          <td className="td font-medium text-slate-900">{row.sale_month}</td>
                          <td className="td text-right">{formatNumber(row.total_orders)}</td>
                          <td className="td text-right">{formatNumber(row.total_units_sold)}</td>
                          <td className="td text-right">{formatMoney(row.gross_subtotal)}</td>
                          <td className="td text-right text-rose-600">{formatMoney(row.total_discounts)}</td>
                          <td className="td text-right">{formatMoney(row.total_tax)}</td>
                          <td className="td text-right font-semibold text-slate-900">{formatMoney(row.net_revenue)}</td>
                          <td className="td text-right text-slate-600">{formatMoney(row.avg_order_value)}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            </div>
          )}

          {tab === 'restock' && (
            <div className="card overflow-hidden">
              <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-200 px-5 py-4">
                <div>
                  <h2 className="text-base font-semibold text-slate-900">Restock Requirements</h2>
                  <p className="text-xs text-slate-500">
                    Estimated total restock cost: <strong className="text-slate-800">{formatMoney(totalRestockCost)}</strong>
                  </p>
                </div>
                <div className="flex items-center gap-2">
                  <input
                    type="number"
                    min="0"
                    className="input w-44 py-1.5 text-xs"
                    value={threshold}
                    onChange={(e) => setThreshold(e.target.value)}
                    placeholder="Override threshold..."
                  />
                  <button type="button" className="btn-secondary py-1.5 text-xs" onClick={handleExportLowStock} disabled={lowStock.length === 0}>
                    <Download className="h-3.5 w-3.5" /> Export CSV
                  </button>
                </div>
              </div>
              {lowStock.length === 0 ? (
                <EmptyState title="No products below threshold" />
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full">
                    <thead className="bg-slate-50">
                      <tr>
                        <th className="th">Product</th>
                        <th className="th">Category</th>
                        <th className="th">Supplier</th>
                        <th className="th text-right">Stock / Reorder</th>
                        <th className="th text-right">Shortage</th>
                        <th className="th text-right">Est. Cost</th>
                        <th className="th">Status</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-100">
                      {lowStock.map((item) => (
                        <tr key={item.product_id} className="hover:bg-slate-50/70">
                          <td className="td">
                            <p className="font-medium text-slate-900">{item.product_name}</p>
                            <p className="font-mono text-xs text-slate-400">{item.sku}</p>
                          </td>
                          <td className="td text-slate-600">{item.category_name}</td>
                          <td className="td text-slate-600">
                            {item.supplier_name || '—'}
                            {item.supplier_phone && <p className="text-xs text-slate-400">{item.supplier_phone}</p>}
                          </td>
                          <td className="td text-right">{item.stock_qty} / {item.reorder_level}</td>
                          <td className="td text-right font-semibold text-rose-600">{formatNumber(item.shortage_qty)}</td>
                          <td className="td text-right font-medium">{formatMoney(item.estimated_restock_cost)}</td>
                          <td className="td"><StatusBadge status={item.stock_status} /></td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}

          {tab === 'suppliers' && (
            <div className="card overflow-hidden">
              <div className="flex items-center justify-between border-b border-slate-200 px-5 py-4">
                <div>
                  <h2 className="text-base font-semibold text-slate-900">Supplier Purchase Summary</h2>
                  <p className="text-xs text-slate-500">Source: supplier_purchase_summary SQL view</p>
                </div>
                <button type="button" className="btn-secondary py-1.5 text-xs" onClick={handleExportSuppliers} disabled={suppliers.length === 0}>
                  <Download className="h-3.5 w-3.5" /> Export CSV
                </button>
              </div>
              <div className="overflow-x-auto">
                <table className="w-full">
                  <thead className="bg-slate-50">
                    <tr>
                      <th className="th">Company</th>
                      <th className="th">City</th>
                      <th className="th text-right">Orders</th>
                      <th className="th text-right">Units Supplied</th>
                      <th className="th text-right">Total Spend</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {[...suppliers]
                      .sort((a, b) => Number(b.total_spend || 0) - Number(a.total_spend || 0))
                      .map((s) => (
                        <tr key={s.supplier_id} className="hover:bg-slate-50/70">
                          <td className="td font-medium text-slate-900">{s.company_name}</td>
                          <td className="td text-slate-600">{s.city || '—'}</td>
                          <td className="td text-right">{formatNumber(s.total_purchase_orders)}</td>
                          <td className="td text-right">{formatNumber(s.total_units_supplied)}</td>
                          <td className="td text-right font-semibold text-slate-900">{formatMoney(s.total_spend)}</td>
                        </tr>
                      ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {tab === 'top' && (
            <div className="space-y-6">
              <div className="card p-5">
                <h2 className="mb-1 text-base font-semibold text-slate-900">Top 5 Selling Products — Revenue vs Profit</h2>
                <p className="mb-4 text-xs text-slate-500">Provided by GET /api/dashboard/summary (top_selling_products view)</p>
                {topProducts.length === 0 ? (
                  <EmptyState title="No product sales yet" />
                ) : (
                  <div className="h-72 w-full">
                    <ResponsiveContainer width="100%" height="100%">
                      <BarChart data={topProducts} margin={{ top: 8, right: 16, left: 4, bottom: 0 }}>
                        <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" vertical={false} />
                        <XAxis dataKey="sku" tick={{ fontSize: 12, fill: '#64748b' }} tickLine={false} />
                        <YAxis tick={{ fontSize: 12, fill: '#64748b' }} axisLine={false} tickLine={false} />
                        <Tooltip formatter={(val) => formatMoney(val)} />
                        <Legend wrapperStyle={{ fontSize: '12px' }} />
                        <Bar dataKey="total_revenue" name="Revenue" fill="#4f46e5" radius={[6, 6, 0, 0]} maxBarSize={44} />
                        <Bar dataKey="estimated_gross_profit" name="Est. Gross Profit" fill="#10b981" radius={[6, 6, 0, 0]} maxBarSize={44} />
                      </BarChart>
                    </ResponsiveContainer>
                  </div>
                )}
              </div>
              <div className="card overflow-hidden">
                <table className="w-full">
                  <thead className="bg-slate-50">
                    <tr>
                      <th className="th">Product</th>
                      <th className="th">Category</th>
                      <th className="th text-right">Units Sold</th>
                      <th className="th text-right">Revenue</th>
                      <th className="th text-right">Est. Gross Profit</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {topProducts.map((p) => (
                      <tr key={p.product_id} className="hover:bg-slate-50/70">
                        <td className="td">
                          <p className="font-medium text-slate-900">{p.product_name}</p>
                          <p className="font-mono text-xs text-slate-400">{p.sku}</p>
                        </td>
                        <td className="td text-slate-600">{p.category_name}</td>
                        <td className="td text-right font-medium">{formatNumber(p.total_units_sold)}</td>
                        <td className="td text-right font-semibold text-slate-900">{formatMoney(p.total_revenue)}</td>
                        <td className="td text-right font-medium text-emerald-700">{formatMoney(p.estimated_gross_profit)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </>
      )}
    </div>
  );
}
