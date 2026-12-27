import { useCallback, useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import {
  Package,
  DollarSign,
  ReceiptText,
  Users,
  AlertTriangle,
  PackageX,
  RefreshCw,
  ArrowRight,
  Plus,
} from 'lucide-react';
import {
  ResponsiveContainer,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
} from 'recharts';
import { getDashboardSummary, getMonthlySales, getLowStockProducts } from '../services/dashboardService';
import { getSales } from '../services/saleService';
import { useSettings } from '../hooks/useSettings';
import PageHeader from '../components/common/PageHeader';
import KpiCard from '../components/common/KpiCard';
import StatusBadge from '../components/common/StatusBadge';
import LoadingState from '../components/common/LoadingState';
import Alert from '../components/common/Alert';
import EmptyState from '../components/common/EmptyState';
import { getErrorMessage } from '../utils/errors';
import { formatDate, formatMonthLabel, formatNumber } from '../utils/format';

export default function DashboardPage() {
  const { formatMoney } = useSettings();
  const navigate = useNavigate();

  const [summary, setSummary] = useState(null);
  const [monthlySales, setMonthlySales] = useState([]);
  const [lowStock, setLowStock] = useState([]);
  const [recentSales, setRecentSales] = useState([]);
  const [selectedYear, setSelectedYear] = useState(String(new Date().getFullYear()));
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const loadData = useCallback(async (yearVal) => {
    setLoading(true);
    setError('');
    try {
      const [sumData, msData, lsData, salesData] = await Promise.all([
        getDashboardSummary(),
        getMonthlySales(yearVal === 'all' ? undefined : Number(yearVal)),
        getLowStockProducts(),
        getSales({ page: 1, limit: 5 }),
      ]);
      setSummary(sumData);
      setMonthlySales(Array.isArray(msData) ? msData : []);
      setLowStock(Array.isArray(lsData) ? lsData : []);
      setRecentSales(salesData?.items || []);
    } catch (err) {
      setError(getErrorMessage(err));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData(selectedYear);
  }, [loadData, selectedYear]);

  const chartData = monthlySales.map((row) => ({
    label: formatMonthLabel(row.sale_month),
    sale_month: row.sale_month,
    net_revenue: Number(row.net_revenue || 0),
    total_orders: Number(row.total_orders || 0),
    total_units_sold: Number(row.total_units_sold || 0),
  }));

  const inv = summary?.inventory || {};
  const salesStats = summary?.sales || {};
  const purchaseStats = summary?.purchases || {};
  const entities = summary?.entities || {};
  const topProducts = summary?.top_selling_products || [];

  const inStockCount = Math.max(
    Number(inv.active_products || 0) - Number(inv.low_stock_count || 0) - Number(inv.out_of_stock_count || 0),
    0
  );

  return (
    <div>
      <PageHeader
        title="Dashboard"
        description="Real-time overview of inventory health, sales revenue, and replenishment needs."
        actions={
          <>
            <button type="button" className="btn-secondary" onClick={() => loadData(selectedYear)} disabled={loading}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </button>
            <Link to="/sales" state={{ openNew: true }} className="btn-primary">
              <Plus className="h-4 w-4" />
              New Sale
            </Link>
          </>
        }
      />

      {error && (
        <Alert type="error" title="Failed to load dashboard" className="mb-6">
          {error}
        </Alert>
      )}

      {loading && !summary ? (
        <LoadingState message="Loading live metrics from database..." />
      ) : (
        <div className="space-y-6">
          {/* Primary KPIs */}
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">
            <KpiCard
              title="Total Products"
              value={formatNumber(inv.total_products)}
              subtitle={`${formatNumber(inv.active_products)} active · ${formatNumber(inv.total_units_in_stock)} units`}
              icon={Package}
              tone="brand"
              onClick={() => navigate('/products')}
            />
            <KpiCard
              title="Inventory Value (Cost)"
              value={formatMoney(inv.inventory_cost_value)}
              subtitle={`Retail value: ${formatMoney(inv.inventory_retail_value)}`}
              icon={DollarSign}
              tone="sky"
              onClick={() => navigate('/reports')}
            />
            <KpiCard
              title="Total Sales Revenue"
              value={formatMoney(salesStats.total_revenue)}
              subtitle={`${formatNumber(salesStats.total_completed_sales)} completed · Avg ${formatMoney(salesStats.avg_order_value)}`}
              icon={ReceiptText}
              tone="emerald"
              onClick={() => navigate('/sales')}
            />
            <KpiCard
              title="Total Customers"
              value={formatNumber(entities.total_customers)}
              subtitle={`${formatNumber(entities.total_suppliers)} suppliers · ${formatNumber(entities.total_categories)} categories`}
              icon={Users}
              tone="slate"
              onClick={() => navigate('/customers')}
            />
            <KpiCard
              title="Low-Stock Products"
              value={formatNumber(inv.low_stock_count)}
              subtitle="At or below reorder level"
              icon={AlertTriangle}
              tone="amber"
              onClick={() => navigate('/products?low_stock=true')}
            />
            <KpiCard
              title="Out-of-Stock Products"
              value={formatNumber(inv.out_of_stock_count)}
              subtitle="Requires immediate restock"
              icon={PackageX}
              tone="rose"
              onClick={() => navigate('/reports')}
            />
          </div>

          {/* Monthly Sales Chart + Inventory Summary */}
          <div className="grid grid-cols-1 gap-6 xl:grid-cols-3">
            <div className="card p-5 xl:col-span-2">
              <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
                <div>
                  <h2 className="text-base font-semibold text-slate-900">Monthly Sales Revenue</h2>
                  <p className="text-xs text-slate-500">Completed invoices aggregated via monthly_sales_report view</p>
                </div>
                <select
                  value={selectedYear}
                  onChange={(e) => setSelectedYear(e.target.value)}
                  className="input w-auto py-1.5 text-xs"
                  aria-label="Filter year"
                >
                  <option value="2026">2026</option>
                  <option value="2025">2025</option>
                  <option value="all">All years</option>
                </select>
              </div>

              {chartData.length === 0 ? (
                <EmptyState
                  title="No monthly sales data"
                  description="No completed sales were found for the selected period."
                />
              ) : (
                <div className="h-72 w-full">
                  <ResponsiveContainer width="100%" height="100%">
                    <BarChart data={chartData} margin={{ top: 8, right: 12, left: 4, bottom: 0 }}>
                      <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" vertical={false} />
                      <XAxis dataKey="label" tick={{ fontSize: 12, fill: '#64748b' }} axisLine={{ stroke: '#cbd5e1' }} tickLine={false} />
                      <YAxis
                        tick={{ fontSize: 12, fill: '#64748b' }}
                        axisLine={false}
                        tickLine={false}
                        tickFormatter={(v) => (v >= 1000 ? `${(v / 1000).toFixed(0)}k` : v)}
                      />
                      <Tooltip
                        formatter={(val) => [formatMoney(val), 'Net Revenue']}
                        contentStyle={{
                          borderRadius: '8px',
                          border: '1px solid #e2e8f0',
                          boxShadow: '0 4px 12px rgba(15,23,42,0.08)',
                          fontSize: '12px',
                        }}
                      />
                      <Bar dataKey="net_revenue" fill="#4f46e5" radius={[6, 6, 0, 0]} maxBarSize={44} />
                    </BarChart>
                  </ResponsiveContainer>
                </div>
              )}
            </div>

            <div className="card flex flex-col p-5">
              <h2 className="text-base font-semibold text-slate-900">Inventory Summary</h2>
              <p className="text-xs text-slate-500">Current active catalog breakdown</p>

              <div className="mt-5 space-y-4">
                {[
                  { label: 'Healthy Stock', count: inStockCount, color: 'bg-emerald-500', badge: 'IN_STOCK' },
                  { label: 'Low Stock', count: Number(inv.low_stock_count || 0), color: 'bg-amber-500', badge: 'LOW_STOCK' },
                  { label: 'Out of Stock', count: Number(inv.out_of_stock_count || 0), color: 'bg-rose-500', badge: 'OUT_OF_STOCK' },
                ].map((row) => {
                  const total = Math.max(Number(inv.active_products || 0), 1);
                  const pct = Math.round((row.count / total) * 100);
                  return (
                    <div key={row.label}>
                      <div className="mb-1.5 flex items-center justify-between text-sm">
                        <span className="font-medium text-slate-700">{row.label}</span>
                        <span className="text-xs font-semibold text-slate-900">
                          {formatNumber(row.count)} ({pct}%)
                        </span>
                      </div>
                      <div className="h-2 w-full overflow-hidden rounded-full bg-slate-100">
                        <div className={`h-full rounded-full ${row.color}`} style={{ width: `${pct}%` }} />
                      </div>
                    </div>
                  );
                })}
              </div>

              <div className="mt-6 space-y-2.5 border-t border-slate-200 pt-4 text-sm">
                <div className="flex items-center justify-between">
                  <span className="text-slate-500">Total Units in Stock</span>
                  <span className="font-semibold text-slate-900">{formatNumber(inv.total_units_in_stock)}</span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-slate-500">Potential Gross Margin</span>
                  <span className="font-semibold text-emerald-700">
                    {formatMoney(Number(inv.inventory_retail_value || 0) - Number(inv.inventory_cost_value || 0))}
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-slate-500">Total Purchase Spend</span>
                  <span className="font-semibold text-slate-900">{formatMoney(purchaseStats.total_purchase_spend)}</span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-slate-500">Completed Purchases</span>
                  <span className="font-semibold text-slate-900">{formatNumber(purchaseStats.total_completed_purchases)}</span>
                </div>
              </div>
            </div>
          </div>

          {/* Top Selling Products & Recent Sales */}
          <div className="grid grid-cols-1 gap-6 xl:grid-cols-2">
            <div className="card overflow-hidden">
              <div className="flex items-center justify-between border-b border-slate-200 px-5 py-4">
                <div>
                  <h2 className="text-base font-semibold text-slate-900">Top-Selling Products</h2>
                  <p className="text-xs text-slate-500">Top 5 by units sold</p>
                </div>
                <Link to="/reports" className="inline-flex items-center gap-1 text-xs font-medium text-brand-600 hover:text-brand-700">
                  Full report <ArrowRight className="h-3.5 w-3.5" />
                </Link>
              </div>
              {topProducts.length === 0 ? (
                <EmptyState title="No sales yet" description="Top-selling products will appear once sales are recorded." />
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full">
                    <thead className="bg-slate-50">
                      <tr>
                        <th className="th">Product</th>
                        <th className="th text-right">Units</th>
                        <th className="th text-right">Revenue</th>
                        <th className="th text-right">Est. Profit</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-100">
                      {topProducts.map((item) => (
                        <tr key={item.product_id} className="hover:bg-slate-50/70">
                          <td className="td">
                            <Link
                              to={`/products/${item.product_id}`}
                              className="font-medium text-slate-900 hover:text-brand-600"
                            >
                              {item.product_name}
                            </Link>
                            <p className="text-xs text-slate-400">
                              {item.sku} · {item.category_name}
                            </p>
                          </td>
                          <td className="td text-right font-medium">{formatNumber(item.total_units_sold)}</td>
                          <td className="td text-right font-medium text-slate-900">{formatMoney(item.total_revenue)}</td>
                          <td className="td text-right text-emerald-700">{formatMoney(item.estimated_gross_profit)}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>

            <div className="card overflow-hidden">
              <div className="flex items-center justify-between border-b border-slate-200 px-5 py-4">
                <div>
                  <h2 className="text-base font-semibold text-slate-900">Recent Sales</h2>
                  <p className="text-xs text-slate-500">Latest 5 invoices</p>
                </div>
                <Link to="/sales" className="inline-flex items-center gap-1 text-xs font-medium text-brand-600 hover:text-brand-700">
                  View all <ArrowRight className="h-3.5 w-3.5" />
                </Link>
              </div>
              {recentSales.length === 0 ? (
                <EmptyState title="No recent sales" description="Create a sale to see it here." />
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full">
                    <thead className="bg-slate-50">
                      <tr>
                        <th className="th">Invoice</th>
                        <th className="th">Customer</th>
                        <th className="th">Date</th>
                        <th className="th text-right">Total</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-100">
                      {recentSales.map((sale) => (
                        <tr key={sale.sale_id} className="hover:bg-slate-50/70">
                          <td className="td">
                            <Link
                              to={`/sales/${sale.sale_id}`}
                              className="font-mono text-xs font-medium text-brand-600 hover:underline"
                            >
                              {sale.invoice_number}
                            </Link>
                          </td>
                          <td className="td truncate max-w-[160px]">{sale.customer_name}</td>
                          <td className="td text-xs text-slate-500">{formatDate(sale.sale_date)}</td>
                          <td className="td text-right font-semibold text-slate-900">
                            {formatMoney(sale.total_amount)}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          </div>

          {/* Low Stock Alerts */}
          <div className="card overflow-hidden">
            <div className="flex items-center justify-between border-b border-slate-200 px-5 py-4">
              <div>
                <h2 className="text-base font-semibold text-slate-900">Low-Stock &amp; Out-of-Stock Alerts</h2>
                <p className="text-xs text-slate-500">Generated by get_low_stock_products stored procedure</p>
              </div>
              <Link to="/purchases" className="inline-flex items-center gap-1 text-xs font-medium text-brand-600 hover:text-brand-700">
                Restock via Purchases <ArrowRight className="h-3.5 w-3.5" />
              </Link>
            </div>
            {lowStock.length === 0 ? (
              <EmptyState title="All active products are well stocked" description="No items are currently at or below reorder level." />
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full">
                  <thead className="bg-slate-50">
                    <tr>
                      <th className="th">Product</th>
                      <th className="th">Supplier</th>
                      <th className="th text-right">Stock / Reorder</th>
                      <th className="th text-right">Shortage</th>
                      <th className="th text-right">Est. Restock Cost</th>
                      <th className="th">Status</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {lowStock.slice(0, 8).map((item) => (
                      <tr key={item.product_id} className="hover:bg-slate-50/70">
                        <td className="td">
                          <Link
                            to={`/products/${item.product_id}`}
                            className="font-medium text-slate-900 hover:text-brand-600"
                          >
                            {item.product_name}
                          </Link>
                          <p className="text-xs text-slate-400">
                            {item.sku} · {item.category_name}
                          </p>
                        </td>
                        <td className="td text-slate-600">{item.supplier_name || '—'}</td>
                        <td className="td text-right">
                          <span className="font-semibold text-slate-900">{formatNumber(item.stock_qty)}</span>
                          <span className="text-slate-400"> / {formatNumber(item.reorder_level)}</span>
                        </td>
                        <td className="td text-right font-medium text-rose-600">{formatNumber(item.shortage_qty)}</td>
                        <td className="td text-right font-medium">{formatMoney(item.estimated_restock_cost)}</td>
                        <td className="td">
                          <StatusBadge status={item.stock_status} />
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
