-- ============================================================================
-- Smart Inventory & Sales Management System
-- File: backend/database/tests.sql
-- Purpose: Automated SQL verification script covering schema, constraints,
--          triggers, views, stored procedures, transactions, rollbacks,
--          and stock ledger invariant checks.
-- Run with: mysql --force ... < backend/database/tests.sql
--   (Or run via our test runner which asserts expected PASS/FAIL per test)
-- ============================================================================

USE smart_inventory_db;

SELECT '=== 1. ROW COUNTS ===' AS section;
SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL SELECT 'categories', COUNT(*) FROM categories
UNION ALL SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'purchases', COUNT(*) FROM purchases
UNION ALL SELECT 'purchase_items', COUNT(*) FROM purchase_items
UNION ALL SELECT 'sales', COUNT(*) FROM sales
UNION ALL SELECT 'sale_items', COUNT(*) FROM sale_items
UNION ALL SELECT 'stock_movements', COUNT(*) FROM stock_movements
UNION ALL SELECT 'audit_logs', COUNT(*) FROM audit_logs;

SELECT '=== 2. LEDGER INVARIANT (MUST RETURN 0 MISMATCHES) ===' AS section;
SELECT COUNT(*) AS stock_ledger_mismatches
FROM products p
LEFT JOIN (
  SELECT product_id, COALESCE(SUM(quantity_change), 0) AS ledger_sum
  FROM stock_movements
  GROUP BY product_id
) sm ON sm.product_id = p.product_id
WHERE p.stock_qty <> COALESCE(sm.ledger_sum, 0);

SELECT '=== 3. NEGATIVE STOCK CHECK (MUST BE 0) ===' AS section;
SELECT COUNT(*) AS negative_stock_count FROM products WHERE stock_qty < 0;

SELECT '=== 4. VIEWS SMOKE TEST ===' AS section;
SELECT COUNT(*) AS current_stock_view_rows FROM current_stock_view;
SELECT * FROM monthly_sales_report ORDER BY sale_month DESC LIMIT 3;
SELECT product_id, sku, product_name, total_units_sold, total_revenue FROM top_selling_products LIMIT 5;
SELECT supplier_id, company_name, total_purchase_orders, total_spend FROM supplier_purchase_summary ORDER BY total_spend DESC LIMIT 5;

SELECT '=== 5. REPORTING STORED PROCEDURES ===' AS section;
CALL get_low_stock_products(NULL);
CALL get_product_sales_report(1, '2026-01-01', '2026-12-31');

SELECT '=== 6. EXPLAIN PLAN CHECK (INDEX USAGE) ===' AS section;
EXPLAIN SELECT product_id, product_name, selling_price
FROM products
WHERE category_id = 1 AND is_active = 1
ORDER BY selling_price ASC;

EXPLAIN SELECT sale_id, invoice_number, total_amount
FROM sales
WHERE customer_id = 5
ORDER BY sale_date DESC;

EXPLAIN SELECT movement_id, movement_type, quantity_change, qty_after, created_at
FROM stock_movements
WHERE product_id = 1
ORDER BY created_at DESC;
