-- ============================================================================
-- Smart Inventory & Sales Management System
-- File: backend/database/views.sql
-- Purpose: Reporting and operational SQL views
-- ============================================================================

USE smart_inventory_db;

DROP VIEW IF EXISTS current_stock_view;
DROP VIEW IF EXISTS monthly_sales_report;
DROP VIEW IF EXISTS top_selling_products;
DROP VIEW IF EXISTS supplier_purchase_summary;

-- ----------------------------------------------------------------------------
-- 1. current_stock_view
-- Real-time inventory valuation, category, preferred supplier, and stock status.
-- ----------------------------------------------------------------------------
CREATE VIEW current_stock_view AS
SELECT
  p.product_id,
  p.sku,
  p.product_name,
  c.category_id,
  c.category_name,
  sup.supplier_id,
  sup.company_name AS supplier_name,
  p.unit,
  p.cost_price,
  p.selling_price,
  p.stock_qty,
  p.reorder_level,
  ROUND(p.stock_qty * p.cost_price, 2) AS stock_cost_value,
  ROUND(p.stock_qty * p.selling_price, 2) AS stock_retail_value,
  ROUND(p.selling_price - p.cost_price, 2) AS unit_margin,
  CASE
    WHEN p.stock_qty = 0 THEN 'OUT_OF_STOCK'
    WHEN p.stock_qty <= p.reorder_level THEN 'LOW_STOCK'
    ELSE 'IN_STOCK'
  END AS stock_status,
  p.is_active,
  p.updated_at
FROM products p
INNER JOIN categories c ON c.category_id = p.category_id
LEFT JOIN suppliers sup ON sup.supplier_id = p.supplier_id;

-- ----------------------------------------------------------------------------
-- 2. monthly_sales_report
-- Completed sales aggregated by year-month (orders, units, discounts, revenue).
-- ----------------------------------------------------------------------------
CREATE VIEW monthly_sales_report AS
SELECT
  DATE_FORMAT(s.sale_date, '%Y-%m') AS sale_month,
  YEAR(s.sale_date) AS sale_year,
  MONTH(s.sale_date) AS sale_month_num,
  COUNT(s.sale_id) AS total_orders,
  COALESCE(SUM(si.quantity), 0) AS total_units_sold,
  ROUND(SUM(s.subtotal), 2) AS gross_subtotal,
  ROUND(SUM(s.discount_amount), 2) AS total_discounts,
  ROUND(SUM(s.tax_amount), 2) AS total_tax,
  ROUND(SUM(s.total_amount), 2) AS net_revenue,
  ROUND(SUM(s.total_amount) / NULLIF(COUNT(s.sale_id), 0), 2) AS avg_order_value
FROM sales s
LEFT JOIN (
  SELECT sale_id, SUM(quantity) AS quantity
  FROM sale_items
  GROUP BY sale_id
) si ON si.sale_id = s.sale_id
WHERE s.status = 'COMPLETED'
GROUP BY
  DATE_FORMAT(s.sale_date, '%Y-%m'),
  YEAR(s.sale_date),
  MONTH(s.sale_date);

-- ----------------------------------------------------------------------------
-- 3. top_selling_products
-- Product-level completed sales performance with estimated gross profit.
-- ----------------------------------------------------------------------------
CREATE VIEW top_selling_products AS
SELECT
  p.product_id,
  p.sku,
  p.product_name,
  c.category_name,
  COUNT(DISTINCT s.sale_id) AS order_count,
  COALESCE(SUM(CASE WHEN s.sale_id IS NOT NULL THEN si.quantity ELSE 0 END), 0) AS total_units_sold,
  ROUND(COALESCE(SUM(CASE WHEN s.sale_id IS NOT NULL THEN si.line_total ELSE 0 END), 0), 2) AS total_revenue,
  ROUND(COALESCE(SUM(CASE WHEN s.sale_id IS NOT NULL THEN si.quantity * p.cost_price ELSE 0 END), 0), 2) AS estimated_cost,
  ROUND(COALESCE(SUM(CASE WHEN s.sale_id IS NOT NULL THEN si.line_total - (si.quantity * p.cost_price) ELSE 0 END), 0), 2) AS estimated_gross_profit,
  p.stock_qty AS current_stock_qty
FROM products p
INNER JOIN categories c ON c.category_id = p.category_id
LEFT JOIN sale_items si ON si.product_id = p.product_id
LEFT JOIN sales s ON s.sale_id = si.sale_id AND s.status = 'COMPLETED'
GROUP BY
  p.product_id,
  p.sku,
  p.product_name,
  c.category_name,
  p.stock_qty
ORDER BY total_units_sold DESC, total_revenue DESC;

-- ----------------------------------------------------------------------------
-- 4. supplier_purchase_summary
-- Completed purchase totals, order frequency, and units sourced per supplier.
-- ----------------------------------------------------------------------------
CREATE VIEW supplier_purchase_summary AS
SELECT
  sup.supplier_id,
  sup.company_name,
  sup.contact_name,
  sup.email,
  sup.phone,
  sup.city,
  COUNT(DISTINCT pu.purchase_id) AS total_purchase_orders,
  COALESCE(SUM(pi_agg.units_supplied), 0) AS total_units_supplied,
  ROUND(COALESCE(SUM(pu.total_amount), 0), 2) AS total_spend,
  MAX(pu.purchase_date) AS last_purchase_date,
  sup.is_active
FROM suppliers sup
LEFT JOIN purchases pu
  ON pu.supplier_id = sup.supplier_id
  AND pu.status = 'COMPLETED'
LEFT JOIN (
  SELECT purchase_id, SUM(quantity) AS units_supplied
  FROM purchase_items
  GROUP BY purchase_id
) pi_agg ON pi_agg.purchase_id = pu.purchase_id
GROUP BY
  sup.supplier_id,
  sup.company_name,
  sup.contact_name,
  sup.email,
  sup.phone,
  sup.city,
  sup.is_active;
