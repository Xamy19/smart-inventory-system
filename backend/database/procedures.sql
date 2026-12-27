-- ============================================================================
-- Smart Inventory & Sales Management System
-- File: backend/database/procedures.sql
-- Purpose: Transactional stored procedures and reporting routines
-- Procedures:
--   1. add_product
--   2. complete_purchase  (transactional, SELECT ... FOR UPDATE)
--   3. complete_sale      (transactional, SELECT ... FOR UPDATE)
--   4. get_product_sales_report
--   5. get_low_stock_products
--
-- Stock Update Ownership:
--   complete_purchase / complete_sale lock product rows, validate invariants,
--   and insert headers + line items inside a transaction. Line-item triggers
--   (triggers.sql) perform the single stock_qty mutation and stock_movements
--   insert within the SAME atomic transaction.
-- ============================================================================

USE smart_inventory_db;

DROP PROCEDURE IF EXISTS add_product;
DROP PROCEDURE IF EXISTS complete_purchase;
DROP PROCEDURE IF EXISTS complete_sale;
DROP PROCEDURE IF EXISTS get_product_sales_report;
DROP PROCEDURE IF EXISTS get_low_stock_products;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- 1. add_product
-- Inserts a new product with validation and returns the created product_id.
-- Note: Opening stock (if > 0) automatically logs an 'OPENING' row in
--       stock_movements via trg_products_after_insert.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE add_product(
  IN  p_sku            VARCHAR(50),
  IN  p_product_name   VARCHAR(150),
  IN  p_category_id    INT UNSIGNED,
  IN  p_supplier_id    INT UNSIGNED,
  IN  p_description    TEXT,
  IN  p_unit           VARCHAR(30),
  IN  p_cost_price     DECIMAL(12,2),
  IN  p_selling_price  DECIMAL(12,2),
  IN  p_initial_stock  INT,
  IN  p_reorder_level  INT,
  IN  p_user_id        INT UNSIGNED,
  OUT p_product_id     INT UNSIGNED
)
BEGIN
  DECLARE v_err_msg TEXT;
  DECLARE v_exists INT DEFAULT 0;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
    ROLLBACK;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_err_msg;
  END;

  IF p_sku IS NULL OR TRIM(p_sku) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SKU is required';
  END IF;
  IF p_product_name IS NULL OR TRIM(p_product_name) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product name is required';
  END IF;
  IF p_cost_price < 0 OR p_selling_price < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Prices cannot be negative';
  END IF;
  IF p_initial_stock < 0 OR p_reorder_level < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock and reorder level cannot be negative';
  END IF;

  SELECT COUNT(*) INTO v_exists FROM categories WHERE category_id = p_category_id;
  IF v_exists = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid category_id';
  END IF;

  IF p_supplier_id IS NOT NULL THEN
    SELECT COUNT(*) INTO v_exists FROM suppliers WHERE supplier_id = p_supplier_id;
    IF v_exists = 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid supplier_id';
    END IF;
  END IF;

  START TRANSACTION;
    SET @app_user_id = p_user_id;

    INSERT INTO products (
      sku, product_name, category_id, supplier_id, description, unit,
      cost_price, selling_price, stock_qty, reorder_level, is_active
    ) VALUES (
      TRIM(p_sku),
      TRIM(p_product_name),
      p_category_id,
      p_supplier_id,
      p_description,
      COALESCE(NULLIF(TRIM(p_unit), ''), 'pcs'),
      p_cost_price,
      p_selling_price,
      p_initial_stock,
      p_reorder_level,
      1
    );

    SET p_product_id = LAST_INSERT_ID();
  COMMIT;
END$$

-- ----------------------------------------------------------------------------
-- 2. complete_purchase
-- Atomically creates a COMPLETED purchase order and line items.
-- p_items JSON format:
--   [{"product_id": 1, "quantity": 10, "unit_cost": 50.00}, ...]
-- ----------------------------------------------------------------------------
CREATE PROCEDURE complete_purchase(
  IN  p_invoice_number  VARCHAR(50),
  IN  p_supplier_id     INT UNSIGNED,
  IN  p_created_by      INT UNSIGNED,
  IN  p_purchase_date   DATETIME,
  IN  p_notes           VARCHAR(255),
  IN  p_items           JSON,
  OUT p_purchase_id     INT UNSIGNED
)
BEGIN
  DECLARE v_item_count INT DEFAULT 0;
  DECLARE v_idx INT DEFAULT 0;
  DECLARE v_prev_id INT UNSIGNED DEFAULT 0;
  DECLARE v_min_id INT UNSIGNED DEFAULT NULL;
  DECLARE v_cand_id INT UNSIGNED;
  DECLARE v_prod_id INT UNSIGNED;
  DECLARE v_qty INT;
  DECLARE v_unit_cost DECIMAL(12,2);
  DECLARE v_is_active TINYINT(1);
  DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;
  DECLARE v_exists INT DEFAULT 0;
  DECLARE v_eff_date DATETIME;
  DECLARE v_err_msg TEXT;
  DECLARE v_msg VARCHAR(255);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
    SET @in_inventory_trigger = 0;
    ROLLBACK;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_err_msg;
  END;

  IF p_invoice_number IS NULL OR TRIM(p_invoice_number) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invoice number is required';
  END IF;
  IF p_items IS NULL OR JSON_TYPE(p_items) <> 'ARRAY' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Items must be a valid JSON array';
  END IF;

  SET v_item_count = JSON_LENGTH(p_items);
  IF v_item_count = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Purchase must contain at least one item';
  END IF;

  SELECT COUNT(*) INTO v_exists FROM suppliers WHERE supplier_id = p_supplier_id AND is_active = 1;
  IF v_exists = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Supplier not found or inactive';
  END IF;

  SELECT COUNT(*) INTO v_exists FROM users WHERE user_id = p_created_by AND is_active = 1;
  IF v_exists = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User not found or inactive';
  END IF;

  SET v_eff_date = COALESCE(p_purchase_date, NOW());

  START TRANSACTION;
    SET @app_user_id = p_created_by;

    -- Step 1: Acquire row-level locks in ascending product_id order (deadlock avoidance)
    lock_loop: LOOP
      SET v_min_id = NULL;
      SET v_idx = 0;
      WHILE v_idx < v_item_count DO
        SET v_cand_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].product_id'))) AS UNSIGNED);
        IF v_cand_id IS NULL OR v_cand_id = 0 THEN
          SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Each purchase item must have a valid product_id';
        END IF;
        IF v_cand_id > v_prev_id AND (v_min_id IS NULL OR v_cand_id < v_min_id) THEN
          SET v_min_id = v_cand_id;
        END IF;
        SET v_idx = v_idx + 1;
      END WHILE;

      IF v_min_id IS NULL THEN
        LEAVE lock_loop;
      END IF;

      SET v_prod_id = NULL;
      SELECT product_id, is_active INTO v_prod_id, v_is_active
      FROM products
      WHERE product_id = v_min_id
      FOR UPDATE;

      IF v_prod_id IS NULL THEN
        SET v_msg = CONCAT('Product not found: product_id ', v_min_id);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
      END IF;

      SET v_prev_id = v_min_id;
    END LOOP lock_loop;

    -- Step 2: Insert purchase header
    INSERT INTO purchases (
      invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes
    ) VALUES (
      TRIM(p_invoice_number), p_supplier_id, p_created_by, v_eff_date, 'COMPLETED', 0.00, p_notes
    );
    SET p_purchase_id = LAST_INSERT_ID();

    -- Step 3: Validate & insert each purchase item
    -- (trg_purchase_items_after_insert automatically increments stock_qty & logs stock_movements)
    SET v_idx = 0;
    WHILE v_idx < v_item_count DO
      SET v_prod_id   = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].product_id'))) AS UNSIGNED);
      SET v_qty       = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].quantity'))) AS SIGNED);
      SET v_unit_cost = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].unit_cost'))) AS DECIMAL(12,2));

      IF v_qty IS NULL OR v_qty <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Purchase item quantity must be greater than 0';
      END IF;
      IF v_unit_cost IS NULL OR v_unit_cost < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Purchase item unit_cost must be non-negative';
      END IF;

      INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost)
      VALUES (p_purchase_id, v_prod_id, v_qty, v_unit_cost);

      SET v_total = v_total + (v_qty * v_unit_cost);
      SET v_idx = v_idx + 1;
    END WHILE;

    -- Step 4: Update authoritative header total
    UPDATE purchases
    SET total_amount = ROUND(v_total, 2)
    WHERE purchase_id = p_purchase_id;
  COMMIT;
END$$

-- ----------------------------------------------------------------------------
-- 3. complete_sale
-- Atomically validates stock with SELECT ... FOR UPDATE, creates a COMPLETED
-- sale header & line items, and lets trg_sale_items_after_insert deduct stock
-- and write stock_movements. Rolls back completely on any failure.
-- p_items JSON format:
--   [{"product_id": 1, "quantity": 2, "unit_price": 120.00}, ...]
--   (unit_price optional: defaults to products.selling_price)
-- ----------------------------------------------------------------------------
CREATE PROCEDURE complete_sale(
  IN  p_invoice_number  VARCHAR(50),
  IN  p_customer_id     INT UNSIGNED,
  IN  p_created_by      INT UNSIGNED,
  IN  p_sale_date       DATETIME,
  IN  p_payment_method  VARCHAR(20),
  IN  p_discount_amount DECIMAL(12,2),
  IN  p_tax_amount      DECIMAL(12,2),
  IN  p_notes           VARCHAR(255),
  IN  p_items           JSON,
  OUT p_sale_id         INT UNSIGNED
)
BEGIN
  DECLARE v_item_count INT DEFAULT 0;
  DECLARE v_idx INT DEFAULT 0;
  DECLARE v_prev_id INT UNSIGNED DEFAULT 0;
  DECLARE v_min_id INT UNSIGNED DEFAULT NULL;
  DECLARE v_cand_id INT UNSIGNED;
  DECLARE v_prod_id INT UNSIGNED;
  DECLARE v_stock_qty INT;
  DECLARE v_is_active TINYINT(1);
  DECLARE v_default_price DECIMAL(12,2);
  DECLARE v_qty INT;
  DECLARE v_requested_qty INT;
  DECLARE v_unit_price DECIMAL(12,2);
  DECLARE v_raw_price TEXT;
  DECLARE v_subtotal DECIMAL(12,2) DEFAULT 0.00;
  DECLARE v_discount DECIMAL(12,2) DEFAULT 0.00;
  DECLARE v_tax DECIMAL(12,2) DEFAULT 0.00;
  DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;
  DECLARE v_exists INT DEFAULT 0;
  DECLARE v_eff_date DATETIME;
  DECLARE v_pay_method VARCHAR(20);
  DECLARE v_err_msg TEXT;
  DECLARE v_msg VARCHAR(255);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
    SET @in_inventory_trigger = 0;
    ROLLBACK;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_err_msg;
  END;

  IF p_invoice_number IS NULL OR TRIM(p_invoice_number) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invoice number is required';
  END IF;
  IF p_items IS NULL OR JSON_TYPE(p_items) <> 'ARRAY' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Items must be a valid JSON array';
  END IF;

  SET v_item_count = JSON_LENGTH(p_items);
  IF v_item_count = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sale must contain at least one item';
  END IF;

  SET v_discount = COALESCE(p_discount_amount, 0.00);
  SET v_tax      = COALESCE(p_tax_amount, 0.00);
  IF v_discount < 0 OR v_tax < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Discount and tax cannot be negative';
  END IF;

  IF p_customer_id IS NOT NULL THEN
    SELECT COUNT(*) INTO v_exists FROM customers WHERE customer_id = p_customer_id;
    IF v_exists = 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer not found';
    END IF;
  END IF;

  SELECT COUNT(*) INTO v_exists FROM users WHERE user_id = p_created_by AND is_active = 1;
  IF v_exists = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User not found or inactive';
  END IF;

  SET v_pay_method = UPPER(COALESCE(NULLIF(TRIM(p_payment_method), ''), 'CASH'));
  IF v_pay_method NOT IN ('CASH', 'CARD', 'MOBILE_BANKING', 'BANK_TRANSFER') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid payment method';
  END IF;

  SET v_eff_date = COALESCE(p_sale_date, NOW());

  START TRANSACTION;
    SET @app_user_id = p_created_by;

    -- Step 1: Lock affected product rows in ascending product_id order & check stock
    lock_loop: LOOP
      SET v_min_id = NULL;
      SET v_idx = 0;
      WHILE v_idx < v_item_count DO
        SET v_cand_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].product_id'))) AS UNSIGNED);
        IF v_cand_id IS NULL OR v_cand_id = 0 THEN
          SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Each sale item must have a valid product_id';
        END IF;
        IF v_cand_id > v_prev_id AND (v_min_id IS NULL OR v_cand_id < v_min_id) THEN
          SET v_min_id = v_cand_id;
        END IF;
        SET v_idx = v_idx + 1;
      END WHILE;

      IF v_min_id IS NULL THEN
        LEAVE lock_loop;
      END IF;

      SET v_prod_id = NULL;
      SELECT product_id, stock_qty, is_active
        INTO v_prod_id, v_stock_qty, v_is_active
      FROM products
      WHERE product_id = v_min_id
      FOR UPDATE;

      IF v_prod_id IS NULL THEN
        SET v_msg = CONCAT('Product not found: product_id ', v_min_id);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
      END IF;

      IF v_is_active = 0 THEN
        SET v_msg = CONCAT('Product is inactive and cannot be sold: product_id ', v_min_id);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
      END IF;

      -- Sum requested quantity for this product across the payload (catches duplicates)
      SET v_requested_qty = 0;
      SET v_idx = 0;
      WHILE v_idx < v_item_count DO
        SET v_cand_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].product_id'))) AS UNSIGNED);
        IF v_cand_id = v_min_id THEN
          SET v_qty = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].quantity'))) AS SIGNED);
          IF v_qty IS NULL OR v_qty <= 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sale item quantity must be greater than 0';
          END IF;
          SET v_requested_qty = v_requested_qty + v_qty;
        END IF;
        SET v_idx = v_idx + 1;
      END WHILE;

      IF v_stock_qty < v_requested_qty THEN
        SET v_msg = CONCAT('Insufficient stock for product_id ', v_min_id,
                           ': available ', v_stock_qty, ', requested ', v_requested_qty);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
      END IF;

      SET v_prev_id = v_min_id;
    END LOOP lock_loop;

    -- Step 2: Insert sale header
    INSERT INTO sales (
      invoice_number, customer_id, created_by, sale_date, payment_method,
      status, subtotal, discount_amount, tax_amount, total_amount, notes
    ) VALUES (
      TRIM(p_invoice_number), p_customer_id, p_created_by, v_eff_date, v_pay_method,
      'COMPLETED', 0.00, 0.00, 0.00, 0.00, p_notes
    );
    SET p_sale_id = LAST_INSERT_ID();

    -- Step 3: Insert sale line items
    -- (trg_sale_items_before_insert guards stock; trg_sale_items_after_insert
    --  deducts products.stock_qty and writes the SALE row in stock_movements)
    SET v_idx = 0;
    WHILE v_idx < v_item_count DO
      SET v_prod_id   = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].product_id'))) AS UNSIGNED);
      SET v_qty       = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].quantity'))) AS SIGNED);
      SET v_raw_price = JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].unit_price')));

      IF v_raw_price IS NULL OR v_raw_price = 'null' OR v_raw_price = '' THEN
        SELECT selling_price INTO v_default_price FROM products WHERE product_id = v_prod_id;
        SET v_unit_price = v_default_price;
      ELSE
        SET v_unit_price = CAST(v_raw_price AS DECIMAL(12,2));
      END IF;

      IF v_unit_price < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sale item unit_price must be non-negative';
      END IF;

      INSERT INTO sale_items (sale_id, product_id, quantity, unit_price)
      VALUES (p_sale_id, v_prod_id, v_qty, v_unit_price);

      SET v_subtotal = v_subtotal + (v_qty * v_unit_price);
      SET v_idx = v_idx + 1;
    END WHILE;

    IF v_discount > v_subtotal THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Discount amount cannot exceed subtotal';
    END IF;

    SET v_total = ROUND(v_subtotal - v_discount + v_tax, 2);

    -- Step 4: Update authoritative header totals
    UPDATE sales
    SET subtotal        = ROUND(v_subtotal, 2),
        discount_amount = ROUND(v_discount, 2),
        tax_amount      = ROUND(v_tax, 2),
        total_amount    = v_total
    WHERE sale_id = p_sale_id;
  COMMIT;
END$$

-- ----------------------------------------------------------------------------
-- 4. get_product_sales_report
-- Returns sales summary and line history for a product within a date range.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE get_product_sales_report(
  IN p_product_id  INT UNSIGNED,
  IN p_start_date  DATE,
  IN p_end_date    DATE
)
BEGIN
  -- Result set 1: Product summary
  SELECT
    p.product_id,
    p.sku,
    p.product_name,
    c.category_name,
    p.stock_qty AS current_stock_qty,
    COUNT(DISTINCT s.sale_id) AS total_orders,
    COALESCE(SUM(CASE WHEN s.sale_id IS NOT NULL THEN si.quantity ELSE 0 END), 0) AS total_units_sold,
    ROUND(COALESCE(SUM(CASE WHEN s.sale_id IS NOT NULL THEN si.line_total ELSE 0 END), 0), 2) AS total_revenue,
    ROUND(COALESCE(AVG(CASE WHEN s.sale_id IS NOT NULL THEN si.unit_price ELSE NULL END), p.selling_price), 2) AS avg_unit_price
  FROM products p
  INNER JOIN categories c ON c.category_id = p.category_id
  LEFT JOIN sale_items si ON si.product_id = p.product_id
  LEFT JOIN sales s
    ON s.sale_id = si.sale_id
    AND s.status = 'COMPLETED'
    AND (p_start_date IS NULL OR DATE(s.sale_date) >= p_start_date)
    AND (p_end_date IS NULL OR DATE(s.sale_date) <= p_end_date)
  WHERE p.product_id = p_product_id
  GROUP BY p.product_id, p.sku, p.product_name, c.category_name, p.stock_qty, p.selling_price;

  -- Result set 2: Individual completed sale lines
  SELECT
    s.sale_id,
    s.invoice_number,
    s.sale_date,
    COALESCE(cu.full_name, 'Walk-in Customer') AS customer_name,
    si.quantity,
    si.unit_price,
    si.line_total
  FROM sale_items si
  INNER JOIN sales s ON s.sale_id = si.sale_id
  LEFT JOIN customers cu ON cu.customer_id = s.customer_id
  WHERE si.product_id = p_product_id
    AND s.status = 'COMPLETED'
    AND (p_start_date IS NULL OR DATE(s.sale_date) >= p_start_date)
    AND (p_end_date IS NULL OR DATE(s.sale_date) <= p_end_date)
  ORDER BY s.sale_date DESC, s.sale_id DESC;
END$$

-- ----------------------------------------------------------------------------
-- 5. get_low_stock_products
-- Returns active products at or below reorder level (or optional threshold).
-- ----------------------------------------------------------------------------
CREATE PROCEDURE get_low_stock_products(
  IN p_threshold_override INT
)
BEGIN
  SELECT
    p.product_id,
    p.sku,
    p.product_name,
    c.category_name,
    sup.company_name AS supplier_name,
    sup.phone AS supplier_phone,
    p.stock_qty,
    p.reorder_level,
    GREATEST(p.reorder_level - p.stock_qty, 0) AS shortage_qty,
    p.cost_price,
    ROUND(GREATEST(p.reorder_level - p.stock_qty, 0) * p.cost_price, 2) AS estimated_restock_cost,
    CASE
      WHEN p.stock_qty = 0 THEN 'OUT_OF_STOCK'
      ELSE 'LOW_STOCK'
    END AS stock_status
  FROM products p
  INNER JOIN categories c ON c.category_id = p.category_id
  LEFT JOIN suppliers sup ON sup.supplier_id = p.supplier_id
  WHERE p.is_active = 1
    AND (
      (p_threshold_override IS NOT NULL AND p.stock_qty <= p_threshold_override)
      OR (p_threshold_override IS NULL AND p.stock_qty <= p.reorder_level)
    )
  ORDER BY p.stock_qty ASC, (p.reorder_level - p.stock_qty) DESC, p.product_name ASC;
END$$

DELIMITER ;
