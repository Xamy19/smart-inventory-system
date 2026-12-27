import { pool } from '../config/db.js';

export async function getDashboardSummary() {
  const [[inventory]] = await pool.execute(
    `SELECT
       COUNT(*) AS total_products,
       SUM(CASE WHEN is_active = 1 THEN 1 ELSE 0 END) AS active_products,
       SUM(CASE WHEN is_active = 1 AND stock_qty = 0 THEN 1 ELSE 0 END) AS out_of_stock_count,
       SUM(CASE WHEN is_active = 1 AND stock_qty > 0 AND stock_qty <= reorder_level THEN 1 ELSE 0 END) AS low_stock_count,
       COALESCE(SUM(stock_qty), 0) AS total_units_in_stock,
       ROUND(COALESCE(SUM(stock_qty * cost_price), 0), 2) AS inventory_cost_value,
       ROUND(COALESCE(SUM(stock_qty * selling_price), 0), 2) AS inventory_retail_value
     FROM products`
  );

  const [[salesStats]] = await pool.execute(
    `SELECT
       COUNT(*) AS total_completed_sales,
       ROUND(COALESCE(SUM(total_amount), 0), 2) AS total_revenue,
       ROUND(COALESCE(AVG(total_amount), 0), 2) AS avg_order_value
     FROM sales
     WHERE status = 'COMPLETED'`
  );

  const [[purchaseStats]] = await pool.execute(
    `SELECT
       COUNT(*) AS total_completed_purchases,
       ROUND(COALESCE(SUM(total_amount), 0), 2) AS total_purchase_spend
     FROM purchases
     WHERE status = 'COMPLETED'`
  );

  const [[counts]] = await pool.execute(
    `SELECT
       (SELECT COUNT(*) FROM categories) AS total_categories,
       (SELECT COUNT(*) FROM suppliers WHERE is_active = 1) AS total_suppliers,
       (SELECT COUNT(*) FROM customers) AS total_customers`
  );

  const [topProducts] = await pool.execute(
    `SELECT product_id, sku, product_name, category_name, total_units_sold, total_revenue, estimated_gross_profit
     FROM top_selling_products
     LIMIT 5`
  );

  return {
    inventory,
    sales: salesStats,
    purchases: purchaseStats,
    entities: counts,
    top_selling_products: topProducts,
  };
}

export async function getMonthlySalesReport({ year } = {}) {
  if (year) {
    const [rows] = await pool.execute(
      `SELECT * FROM monthly_sales_report WHERE sale_year = ? ORDER BY sale_month ASC`,
      [Number(year)]
    );
    return rows;
  }
  const [rows] = await pool.execute(
    `SELECT * FROM monthly_sales_report ORDER BY sale_month ASC`
  );
  return rows;
}

export async function getLowStockProducts({ threshold } = {}) {
  const override = threshold !== undefined && threshold !== '' ? Number(threshold) : null;
  const [resultSets] = await pool.execute('CALL get_low_stock_products(?)', [override]);
  return resultSets[0] || [];
}
