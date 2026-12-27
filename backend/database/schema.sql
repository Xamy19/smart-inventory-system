-- ============================================================================
-- Smart Inventory & Sales Management System
-- File: backend/database/schema.sql
-- Purpose: Core 3NF relational schema (11 tables)
-- Compatibility: MySQL 8.0+ and MariaDB 10.6+ / 13.x
-- ============================================================================

CREATE DATABASE IF NOT EXISTS smart_inventory_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE smart_inventory_db;

-- Drop tables in reverse dependency order for clean re-initialization
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS stock_movements;
DROP TABLE IF EXISTS sale_items;
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS purchase_items;
DROP TABLE IF EXISTS purchases;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 1. users
-- Stores application accounts with hashed passwords and RBAC role.
-- ----------------------------------------------------------------------------
CREATE TABLE users (
  user_id        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name      VARCHAR(100) NOT NULL,
  email          VARCHAR(150) NOT NULL,
  password_hash  VARCHAR(255) NOT NULL,
  role           ENUM('admin', 'staff') NOT NULL DEFAULT 'staff',
  is_active      TINYINT(1) NOT NULL DEFAULT 1,
  created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT uq_users_email UNIQUE (email),
  CONSTRAINT chk_users_is_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. categories
-- Product classification hierarchy (flat 3NF lookup table).
-- ----------------------------------------------------------------------------
CREATE TABLE categories (
  category_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  category_name  VARCHAR(100) NOT NULL,
  description    VARCHAR(255) NULL,
  created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT uq_categories_name UNIQUE (category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. suppliers
-- Vendors providing inventory stock.
-- ----------------------------------------------------------------------------
CREATE TABLE suppliers (
  supplier_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  company_name   VARCHAR(150) NOT NULL,
  contact_name   VARCHAR(100) NOT NULL,
  email          VARCHAR(150) NOT NULL,
  phone          VARCHAR(30) NOT NULL,
  address        VARCHAR(255) NULL,
  city           VARCHAR(100) NULL,
  country        VARCHAR(100) NOT NULL DEFAULT 'Bangladesh',
  is_active      TINYINT(1) NOT NULL DEFAULT 1,
  created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT uq_suppliers_company UNIQUE (company_name),
  CONSTRAINT uq_suppliers_email UNIQUE (email),
  CONSTRAINT chk_suppliers_is_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. products
-- Master product catalog. stock_qty is a maintained aggregate kept strictly
-- consistent with stock_movements via line-item triggers and procedures.
-- ----------------------------------------------------------------------------
CREATE TABLE products (
  product_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  sku            VARCHAR(50) NOT NULL,
  product_name   VARCHAR(150) NOT NULL,
  category_id    INT UNSIGNED NOT NULL,
  supplier_id    INT UNSIGNED NULL,
  description    TEXT NULL,
  unit           VARCHAR(30) NOT NULL DEFAULT 'pcs',
  cost_price     DECIMAL(12,2) NOT NULL,
  selling_price  DECIMAL(12,2) NOT NULL,
  stock_qty      INT NOT NULL DEFAULT 0,
  reorder_level  INT NOT NULL DEFAULT 10,
  is_active      TINYINT(1) NOT NULL DEFAULT 1,
  created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT uq_products_sku UNIQUE (sku),
  CONSTRAINT uq_products_name_category UNIQUE (product_name, category_id),
  CONSTRAINT chk_products_cost_price CHECK (cost_price >= 0),
  CONSTRAINT chk_products_selling_price CHECK (selling_price >= 0),
  CONSTRAINT chk_products_stock_qty CHECK (stock_qty >= 0),
  CONSTRAINT chk_products_reorder_level CHECK (reorder_level >= 0),
  CONSTRAINT chk_products_is_active CHECK (is_active IN (0, 1)),
  CONSTRAINT fk_products_category
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_products_supplier
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. customers
-- Buyers placing sales orders.
-- ----------------------------------------------------------------------------
CREATE TABLE customers (
  customer_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name      VARCHAR(120) NOT NULL,
  email          VARCHAR(150) NULL,
  phone          VARCHAR(30) NOT NULL,
  address        VARCHAR(255) NULL,
  city           VARCHAR(100) NULL,
  created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT uq_customers_email UNIQUE (email),
  CONSTRAINT uq_customers_phone UNIQUE (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6. purchases
-- Purchase order headers from suppliers.
-- ----------------------------------------------------------------------------
CREATE TABLE purchases (
  purchase_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  invoice_number  VARCHAR(50) NOT NULL,
  supplier_id     INT UNSIGNED NOT NULL,
  created_by      INT UNSIGNED NOT NULL,
  purchase_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status          ENUM('PENDING', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'COMPLETED',
  total_amount    DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  notes           VARCHAR(255) NULL,
  created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT uq_purchases_invoice UNIQUE (invoice_number),
  CONSTRAINT chk_purchases_total CHECK (total_amount >= 0),
  CONSTRAINT fk_purchases_supplier
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_purchases_created_by
    FOREIGN KEY (created_by) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 7. purchase_items
-- Line items for each purchase. Historical unit_cost is stored to preserve
-- invoice accuracy when product cost_price changes later.
-- ----------------------------------------------------------------------------
CREATE TABLE purchase_items (
  purchase_item_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  purchase_id       INT UNSIGNED NOT NULL,
  product_id        INT UNSIGNED NOT NULL,
  quantity          INT NOT NULL,
  unit_cost         DECIMAL(12,2) NOT NULL,
  line_total        DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_cost) STORED,

  CONSTRAINT uq_purchase_items_pair UNIQUE (purchase_id, product_id),
  CONSTRAINT chk_purchase_items_qty CHECK (quantity > 0),
  CONSTRAINT chk_purchase_items_cost CHECK (unit_cost >= 0),
  CONSTRAINT fk_purchase_items_purchase
    FOREIGN KEY (purchase_id) REFERENCES purchases(purchase_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_purchase_items_product
    FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 8. sales
-- Customer sales headers. customer_id is nullable for walk-in cash customers.
-- ----------------------------------------------------------------------------
CREATE TABLE sales (
  sale_id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  invoice_number   VARCHAR(50) NOT NULL,
  customer_id      INT UNSIGNED NULL,
  created_by       INT UNSIGNED NOT NULL,
  sale_date        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  payment_method   ENUM('CASH', 'CARD', 'MOBILE_BANKING', 'BANK_TRANSFER') NOT NULL DEFAULT 'CASH',
  status           ENUM('COMPLETED', 'CANCELLED', 'REFUNDED') NOT NULL DEFAULT 'COMPLETED',
  subtotal         DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  discount_amount  DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  tax_amount       DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  total_amount     DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  notes            VARCHAR(255) NULL,
  created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT uq_sales_invoice UNIQUE (invoice_number),
  CONSTRAINT chk_sales_subtotal CHECK (subtotal >= 0),
  CONSTRAINT chk_sales_discount CHECK (discount_amount >= 0),
  CONSTRAINT chk_sales_tax CHECK (tax_amount >= 0),
  CONSTRAINT chk_sales_total CHECK (total_amount >= 0),
  CONSTRAINT chk_sales_discount_lte_sub CHECK (discount_amount <= subtotal),
  CONSTRAINT fk_sales_customer
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_sales_created_by
    FOREIGN KEY (created_by) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 9. sale_items
-- Line items for each sale. Historical unit_price is stored to preserve
-- invoice accuracy when product selling_price changes later.
-- ----------------------------------------------------------------------------
CREATE TABLE sale_items (
  sale_item_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  sale_id       INT UNSIGNED NOT NULL,
  product_id    INT UNSIGNED NOT NULL,
  quantity      INT NOT NULL,
  unit_price    DECIMAL(12,2) NOT NULL,
  line_total    DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,

  CONSTRAINT uq_sale_items_pair UNIQUE (sale_id, product_id),
  CONSTRAINT chk_sale_items_qty CHECK (quantity > 0),
  CONSTRAINT chk_sale_items_price CHECK (unit_price >= 0),
  CONSTRAINT fk_sale_items_sale
    FOREIGN KEY (sale_id) REFERENCES sales(sale_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_sale_items_product
    FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 10. stock_movements
-- Immutable double-entry-style inventory ledger.
-- Invariant: For every product, stock_qty = SUM(quantity_change).
-- ----------------------------------------------------------------------------
CREATE TABLE stock_movements (
  movement_id      BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id       INT UNSIGNED NOT NULL,
  movement_type    ENUM('OPENING', 'PURCHASE', 'SALE', 'ADJUSTMENT', 'RETURN') NOT NULL,
  quantity_change  INT NOT NULL,
  qty_before       INT NOT NULL,
  qty_after        INT NOT NULL,
  reference_type   ENUM('PRODUCT', 'PURCHASE', 'SALE', 'MANUAL') NOT NULL,
  reference_id     INT UNSIGNED NULL,
  notes            VARCHAR(255) NULL,
  created_by       INT UNSIGNED NULL,
  created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT chk_movements_qty_nonzero CHECK (quantity_change <> 0),
  CONSTRAINT chk_movements_qty_before CHECK (qty_before >= 0),
  CONSTRAINT chk_movements_qty_after CHECK (qty_after >= 0),
  CONSTRAINT fk_movements_product
    FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_movements_created_by
    FOREIGN KEY (created_by) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 11. audit_logs
-- Captures INSERT, UPDATE, and DELETE snapshots for critical tables.
-- Passwords are explicitly excluded by triggers.
-- ----------------------------------------------------------------------------
CREATE TABLE audit_logs (
  audit_id    BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  table_name  VARCHAR(64) NOT NULL,
  record_id   VARCHAR(64) NOT NULL,
  action      ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
  old_values  JSON NULL,
  new_values  JSON NULL,
  changed_by  INT UNSIGNED NULL,
  changed_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT fk_audit_changed_by
    FOREIGN KEY (changed_by) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
