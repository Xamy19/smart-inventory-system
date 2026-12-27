-- ============================================================================
-- Smart Inventory & Sales Management System
-- File: backend/database/indexes.sql
-- Purpose: Secondary, composite, and full-text indexes for query optimization
-- Note: Primary keys, UNIQUE constraints, and FK columns already have implicit
--       B-Tree indexes in InnoDB; indexes below target read/reporting patterns.
-- ============================================================================

USE smart_inventory_db;

-- ----------------------------------------------------------------------------
-- Products indexes
-- ----------------------------------------------------------------------------
-- Prefix/equality product name search and alphabetical sorting
CREATE INDEX idx_products_name
  ON products (product_name);

-- Full-text search across product name and description for catalog search bars
CREATE FULLTEXT INDEX ft_products_search
  ON products (product_name, description);

-- Category filtering combined with active status and price sorting
-- Covers: WHERE category_id = ? AND is_active = 1 ORDER BY selling_price
CREATE INDEX idx_products_category_active_price
  ON products (category_id, is_active, selling_price);

-- Supplier catalog lookup filtered by active status
-- Covers: WHERE supplier_id = ? AND is_active = 1
CREATE INDEX idx_products_supplier_active
  ON products (supplier_id, is_active);

-- Low-stock dashboard query acceleration
-- Covers: WHERE is_active = 1 AND stock_qty <= reorder_level
CREATE INDEX idx_products_active_stock_reorder
  ON products (is_active, stock_qty, reorder_level);

-- ----------------------------------------------------------------------------
-- Purchases indexes
-- ----------------------------------------------------------------------------
-- Chronological purchase listing and date-range reporting
CREATE INDEX idx_purchases_date
  ON purchases (purchase_date);

-- Supplier purchase history filtered by status and ordered by date
-- Covers: WHERE supplier_id = ? AND status = 'COMPLETED' ORDER BY purchase_date DESC
CREATE INDEX idx_purchases_supplier_status_date
  ON purchases (supplier_id, status, purchase_date);

-- Status + date index for monthly/completed purchase aggregations
CREATE INDEX idx_purchases_status_date
  ON purchases (status, purchase_date);

-- ----------------------------------------------------------------------------
-- Sales indexes
-- ----------------------------------------------------------------------------
-- Chronological sales listing and date-range queries
CREATE INDEX idx_sales_date
  ON sales (sale_date);

-- Customer purchase history ordered by date
-- Covers: WHERE customer_id = ? ORDER BY sale_date DESC
CREATE INDEX idx_sales_customer_date
  ON sales (customer_id, sale_date);

-- Status + date + total covering-friendly index for monthly sales reports
-- Covers: WHERE status = 'COMPLETED' AND sale_date BETWEEN ? AND ?
CREATE INDEX idx_sales_status_date_total
  ON sales (status, sale_date, total_amount);

-- ----------------------------------------------------------------------------
-- Sale / Purchase items indexes
-- ----------------------------------------------------------------------------
-- Reverse lookup: all sales containing a given product (top sellers & reports)
CREATE INDEX idx_sale_items_product_qty
  ON sale_items (product_id, quantity, line_total);

-- Reverse lookup: all purchases containing a given product
CREATE INDEX idx_purchase_items_product_qty
  ON purchase_items (product_id, quantity, line_total);

-- ----------------------------------------------------------------------------
-- Stock movements indexes
-- ----------------------------------------------------------------------------
-- Per-product chronological stock ledger (most common audit query)
-- Covers: WHERE product_id = ? ORDER BY created_at DESC, movement_id DESC
CREATE INDEX idx_movements_product_created
  ON stock_movements (product_id, created_at, movement_id);

-- Lookup movements linked to a specific document (e.g., all rows for SALE #42)
CREATE INDEX idx_movements_reference
  ON stock_movements (reference_type, reference_id);

-- Filter stock movements by type and date range
CREATE INDEX idx_movements_type_created
  ON stock_movements (movement_type, created_at);

-- ----------------------------------------------------------------------------
-- Audit logs indexes
-- ----------------------------------------------------------------------------
-- Lookup full change history for a single record
-- Covers: WHERE table_name = 'products' AND record_id = '12' ORDER BY changed_at DESC
CREATE INDEX idx_audit_table_record_time
  ON audit_logs (table_name, record_id, changed_at);

-- Filter audit events chronologically across the system
CREATE INDEX idx_audit_changed_at
  ON audit_logs (changed_at);

-- ----------------------------------------------------------------------------
-- Customers & Suppliers search indexes
-- ----------------------------------------------------------------------------
-- Name lookup for customer autocomplete
CREATE INDEX idx_customers_full_name
  ON customers (full_name);

-- City-based filtering for regional analytics
CREATE INDEX idx_suppliers_city
  ON suppliers (city);

CREATE INDEX idx_customers_city
  ON customers (city);
