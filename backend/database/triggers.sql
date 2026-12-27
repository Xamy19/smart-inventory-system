-- ============================================================================
-- Smart Inventory & Sales Management System
-- File: backend/database/triggers.sql
-- Purpose: Single-source-of-truth stock maintenance, negative-stock guards,
--          automatic stock_movements ledger entries, and audit_logs tracking.
--
-- ARCHITECTURE RULE (NO DUPLICATION):
--   * Stored procedures (complete_purchase / complete_sale) manage:
--       - Transaction boundaries (START TRANSACTION / COMMIT / ROLLBACK)
--       - Pessimistic locking (SELECT ... FOR UPDATE in ascending product_id order)
--       - Business validation (active product, sufficient stock, valid totals)
--       - Inserting headers (purchases / sales) and line items
--   * Line-item triggers (trg_purchase_items_after_insert, trg_sale_items_after_insert)
--     are the SINGLE PLACE that mutates products.stock_qty for purchases/sales
--     AND inserts the matching row into stock_movements.
--   * Session flag @in_inventory_trigger prevents trg_products_after_update
--     from duplicating audit noise during normal purchase/sale stock updates.
-- ============================================================================

USE smart_inventory_db;

DROP TRIGGER IF EXISTS trg_products_before_insert;
DROP TRIGGER IF EXISTS trg_products_before_update;
DROP TRIGGER IF EXISTS trg_products_after_insert;
DROP TRIGGER IF EXISTS trg_products_after_update;
DROP TRIGGER IF EXISTS trg_products_after_delete;
DROP TRIGGER IF EXISTS trg_purchase_items_after_insert;
DROP TRIGGER IF EXISTS trg_sale_items_before_insert;
DROP TRIGGER IF EXISTS trg_sale_items_after_insert;
DROP TRIGGER IF EXISTS trg_purchases_after_insert;
DROP TRIGGER IF EXISTS trg_purchases_after_update;
DROP TRIGGER IF EXISTS trg_sales_after_insert;
DROP TRIGGER IF EXISTS trg_sales_after_update;
DROP TRIGGER IF EXISTS trg_users_after_insert;
DROP TRIGGER IF EXISTS trg_users_after_update;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- Product guards (defense-in-depth alongside CHECK constraints)
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_products_before_insert
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
  IF NEW.stock_qty < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Stock quantity cannot be negative';
  END IF;
  IF NEW.cost_price < 0 OR NEW.selling_price < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Product prices cannot be negative';
  END IF;
END$$

CREATE TRIGGER trg_products_before_update
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
  IF NEW.stock_qty < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Insufficient stock: stock quantity cannot become negative';
  END IF;
  IF NEW.cost_price < 0 OR NEW.selling_price < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Product prices cannot be negative';
  END IF;
END$$

-- ----------------------------------------------------------------------------
-- Product audit + opening stock movement
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_products_after_insert
AFTER INSERT ON products
FOR EACH ROW
BEGIN
  INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
  VALUES (
    'products',
    CAST(NEW.product_id AS CHAR),
    'INSERT',
    NULL,
    JSON_OBJECT(
      'sku', NEW.sku,
      'product_name', NEW.product_name,
      'category_id', NEW.category_id,
      'supplier_id', NEW.supplier_id,
      'cost_price', NEW.cost_price,
      'selling_price', NEW.selling_price,
      'stock_qty', NEW.stock_qty,
      'reorder_level', NEW.reorder_level,
      'is_active', NEW.is_active
    ),
    @app_user_id
  );

  -- Record opening balance so SUM(stock_movements.quantity_change) == products.stock_qty
  IF NEW.stock_qty > 0 THEN
    INSERT INTO stock_movements (
      product_id, movement_type, quantity_change, qty_before, qty_after,
      reference_type, reference_id, notes, created_by
    ) VALUES (
      NEW.product_id, 'OPENING', NEW.stock_qty, 0, NEW.stock_qty,
      'PRODUCT', NEW.product_id, 'Initial opening stock balance', @app_user_id
    );
  END IF;
END$$

CREATE TRIGGER trg_products_after_update
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
  -- If stock_qty was changed directly (NOT via purchase/sale line-item trigger),
  -- record a manual ADJUSTMENT movement AND audit it.
  IF NEW.stock_qty <> OLD.stock_qty AND COALESCE(@in_inventory_trigger, 0) = 0 THEN
    INSERT INTO stock_movements (
      product_id, movement_type, quantity_change, qty_before, qty_after,
      reference_type, reference_id, notes, created_by
    ) VALUES (
      NEW.product_id,
      'ADJUSTMENT',
      NEW.stock_qty - OLD.stock_qty,
      OLD.stock_qty,
      NEW.stock_qty,
      'MANUAL',
      NEW.product_id,
      'Manual stock adjustment on products table',
      @app_user_id
    );
  END IF;

  -- Log substantive product changes (or manual stock updates) to audit_logs.
  IF (
    OLD.sku <> NEW.sku
    OR OLD.product_name <> NEW.product_name
    OR OLD.category_id <> NEW.category_id
    OR COALESCE(OLD.supplier_id, 0) <> COALESCE(NEW.supplier_id, 0)
    OR OLD.cost_price <> NEW.cost_price
    OR OLD.selling_price <> NEW.selling_price
    OR OLD.reorder_level <> NEW.reorder_level
    OR OLD.is_active <> NEW.is_active
    OR (OLD.stock_qty <> NEW.stock_qty AND COALESCE(@in_inventory_trigger, 0) = 0)
  ) THEN
    INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
    VALUES (
      'products',
      CAST(NEW.product_id AS CHAR),
      'UPDATE',
      JSON_OBJECT(
        'sku', OLD.sku,
        'product_name', OLD.product_name,
        'category_id', OLD.category_id,
        'supplier_id', OLD.supplier_id,
        'cost_price', OLD.cost_price,
        'selling_price', OLD.selling_price,
        'stock_qty', OLD.stock_qty,
        'reorder_level', OLD.reorder_level,
        'is_active', OLD.is_active
      ),
      JSON_OBJECT(
        'sku', NEW.sku,
        'product_name', NEW.product_name,
        'category_id', NEW.category_id,
        'supplier_id', NEW.supplier_id,
        'cost_price', NEW.cost_price,
        'selling_price', NEW.selling_price,
        'stock_qty', NEW.stock_qty,
        'reorder_level', NEW.reorder_level,
        'is_active', NEW.is_active
      ),
      @app_user_id
    );
  END IF;
END$$

CREATE TRIGGER trg_products_after_delete
AFTER DELETE ON products
FOR EACH ROW
BEGIN
  INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
  VALUES (
    'products',
    CAST(OLD.product_id AS CHAR),
    'DELETE',
    JSON_OBJECT(
      'sku', OLD.sku,
      'product_name', OLD.product_name,
      'category_id', OLD.category_id,
      'supplier_id', OLD.supplier_id,
      'cost_price', OLD.cost_price,
      'selling_price', OLD.selling_price,
      'stock_qty', OLD.stock_qty,
      'reorder_level', OLD.reorder_level,
      'is_active', OLD.is_active
    ),
    NULL,
    @app_user_id
  );
END$$

-- ----------------------------------------------------------------------------
-- Purchase line-item trigger: increases stock & records PURCHASE movement
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_purchase_items_after_insert
AFTER INSERT ON purchase_items
FOR EACH ROW
BEGIN
  DECLARE v_status ENUM('PENDING', 'COMPLETED', 'CANCELLED');
  DECLARE v_created_by INT UNSIGNED;
  DECLARE v_purchase_date DATETIME;
  DECLARE v_invoice VARCHAR(50);
  DECLARE v_qty_before INT;

  SELECT status, created_by, purchase_date, invoice_number
    INTO v_status, v_created_by, v_purchase_date, v_invoice
  FROM purchases
  WHERE purchase_id = NEW.purchase_id;

  IF v_status = 'COMPLETED' THEN
    SELECT stock_qty INTO v_qty_before
    FROM products
    WHERE product_id = NEW.product_id
    FOR UPDATE;

    SET @in_inventory_trigger = 1;
    UPDATE products
    SET stock_qty = stock_qty + NEW.quantity
    WHERE product_id = NEW.product_id;
    SET @in_inventory_trigger = 0;

    INSERT INTO stock_movements (
      product_id, movement_type, quantity_change, qty_before, qty_after,
      reference_type, reference_id, notes, created_by, created_at
    ) VALUES (
      NEW.product_id,
      'PURCHASE',
      NEW.quantity,
      v_qty_before,
      v_qty_before + NEW.quantity,
      'PURCHASE',
      NEW.purchase_id,
      CONCAT('Purchase invoice ', v_invoice),
      v_created_by,
      v_purchase_date
    );
  END IF;
END$$

-- ----------------------------------------------------------------------------
-- Sale line-item triggers: validate non-negative stock, deduct stock & log
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_sale_items_before_insert
BEFORE INSERT ON sale_items
FOR EACH ROW
BEGIN
  DECLARE v_status ENUM('COMPLETED', 'CANCELLED', 'REFUNDED');
  DECLARE v_qty_before INT;
  DECLARE v_msg VARCHAR(255);

  SELECT status INTO v_status
  FROM sales
  WHERE sale_id = NEW.sale_id;

  IF v_status = 'COMPLETED' THEN
    SELECT stock_qty INTO v_qty_before
    FROM products
    WHERE product_id = NEW.product_id
    FOR UPDATE;

    IF v_qty_before < NEW.quantity THEN
      SET v_msg = CONCAT('Insufficient stock for product_id ', NEW.product_id,
                         ': available ', v_qty_before, ', requested ', NEW.quantity);
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
  END IF;
END$$

CREATE TRIGGER trg_sale_items_after_insert
AFTER INSERT ON sale_items
FOR EACH ROW
BEGIN
  DECLARE v_status ENUM('COMPLETED', 'CANCELLED', 'REFUNDED');
  DECLARE v_created_by INT UNSIGNED;
  DECLARE v_sale_date DATETIME;
  DECLARE v_invoice VARCHAR(50);
  DECLARE v_qty_before INT;

  SELECT status, created_by, sale_date, invoice_number
    INTO v_status, v_created_by, v_sale_date, v_invoice
  FROM sales
  WHERE sale_id = NEW.sale_id;

  IF v_status = 'COMPLETED' THEN
    SELECT stock_qty INTO v_qty_before
    FROM products
    WHERE product_id = NEW.product_id
    FOR UPDATE;

    SET @in_inventory_trigger = 1;
    UPDATE products
    SET stock_qty = stock_qty - NEW.quantity
    WHERE product_id = NEW.product_id;
    SET @in_inventory_trigger = 0;

    INSERT INTO stock_movements (
      product_id, movement_type, quantity_change, qty_before, qty_after,
      reference_type, reference_id, notes, created_by, created_at
    ) VALUES (
      NEW.product_id,
      'SALE',
      -NEW.quantity,
      v_qty_before,
      v_qty_before - NEW.quantity,
      'SALE',
      NEW.sale_id,
      CONCAT('Sale invoice ', v_invoice),
      v_created_by,
      v_sale_date
    );
  END IF;
END$$

-- ----------------------------------------------------------------------------
-- Purchase & Sale header audit triggers
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_purchases_after_insert
AFTER INSERT ON purchases
FOR EACH ROW
BEGIN
  INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
  VALUES (
    'purchases',
    CAST(NEW.purchase_id AS CHAR),
    'INSERT',
    NULL,
    JSON_OBJECT(
      'invoice_number', NEW.invoice_number,
      'supplier_id', NEW.supplier_id,
      'status', NEW.status,
      'total_amount', NEW.total_amount,
      'purchase_date', NEW.purchase_date
    ),
    NEW.created_by
  );
END$$

CREATE TRIGGER trg_purchases_after_update
AFTER UPDATE ON purchases
FOR EACH ROW
BEGIN
  IF OLD.status <> NEW.status OR OLD.total_amount <> NEW.total_amount THEN
    INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
    VALUES (
      'purchases',
      CAST(NEW.purchase_id AS CHAR),
      'UPDATE',
      JSON_OBJECT('status', OLD.status, 'total_amount', OLD.total_amount),
      JSON_OBJECT('status', NEW.status, 'total_amount', NEW.total_amount),
      COALESCE(@app_user_id, NEW.created_by)
    );
  END IF;
END$$

CREATE TRIGGER trg_sales_after_insert
AFTER INSERT ON sales
FOR EACH ROW
BEGIN
  INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
  VALUES (
    'sales',
    CAST(NEW.sale_id AS CHAR),
    'INSERT',
    NULL,
    JSON_OBJECT(
      'invoice_number', NEW.invoice_number,
      'customer_id', NEW.customer_id,
      'payment_method', NEW.payment_method,
      'status', NEW.status,
      'total_amount', NEW.total_amount,
      'sale_date', NEW.sale_date
    ),
    NEW.created_by
  );
END$$

CREATE TRIGGER trg_sales_after_update
AFTER UPDATE ON sales
FOR EACH ROW
BEGIN
  IF OLD.status <> NEW.status OR OLD.total_amount <> NEW.total_amount THEN
    INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
    VALUES (
      'sales',
      CAST(NEW.sale_id AS CHAR),
      'UPDATE',
      JSON_OBJECT('status', OLD.status, 'total_amount', OLD.total_amount),
      JSON_OBJECT('status', NEW.status, 'total_amount', NEW.total_amount),
      COALESCE(@app_user_id, NEW.created_by)
    );
  END IF;
END$$

-- ----------------------------------------------------------------------------
-- Users audit triggers (explicitly excludes password_hash!)
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_users_after_insert
AFTER INSERT ON users
FOR EACH ROW
BEGIN
  INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
  VALUES (
    'users',
    CAST(NEW.user_id AS CHAR),
    'INSERT',
    NULL,
    JSON_OBJECT(
      'full_name', NEW.full_name,
      'email', NEW.email,
      'role', NEW.role,
      'is_active', NEW.is_active
    ),
    COALESCE(@app_user_id, NEW.user_id)
  );
END$$

CREATE TRIGGER trg_users_after_update
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
  IF OLD.full_name <> NEW.full_name
     OR OLD.email <> NEW.email
     OR OLD.role <> NEW.role
     OR OLD.is_active <> NEW.is_active THEN
    INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, changed_by)
    VALUES (
      'users',
      CAST(NEW.user_id AS CHAR),
      'UPDATE',
      JSON_OBJECT(
        'full_name', OLD.full_name,
        'email', OLD.email,
        'role', OLD.role,
        'is_active', OLD.is_active
      ),
      JSON_OBJECT(
        'full_name', NEW.full_name,
        'email', NEW.email,
        'role', NEW.role,
        'is_active', NEW.is_active
      ),
      COALESCE(@app_user_id, NEW.user_id)
    );
  END IF;
END$$

DELIMITER ;
