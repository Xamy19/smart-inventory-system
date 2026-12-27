# Database Documentation

## Smart Inventory & Sales Management System

- **Database Name:** `smart_inventory_db`
- **Engine & Charset:** InnoDB, `utf8mb4` / `utf8mb4_unicode_ci`
- **Compatibility:** MySQL 8.0+ and MariaDB 10.6+ / 13.x (verified live on MariaDB 13.0.2)
- **ER Diagram:** See [`er-diagram.md`](er-diagram.md)

---

## 1. Normalization Analysis (3NF)

| Normal Form | How the Schema Satisfies It |
| --- | --- |
| **1NF** | Every column holds atomic values; no repeating groups or comma-separated lists. Purchase and sale lines live in separate `purchase_items` and `sale_items` tables. |
| **2NF** | All non-key attributes depend on the entire primary key. Line-item tables use surrogate PKs (`purchase_item_id`, `sale_item_id`) plus composite unique keys `(purchase_id, product_id)` and `(sale_id, product_id)`. Header metadata (date, supplier/customer, payment method) lives strictly in `purchases`/`sales`. |
| **3NF** | No transitive dependencies: category descriptions live in `categories`, supplier details live in `suppliers`, customer details live in `customers`, and product attributes live in `products`. |

### Intentional, Controlled Exceptions / Trade-offs

1. **Historical price snapshots (`purchase_items.unit_cost`, `sale_items.unit_price`):** These are *not* redundant copies of `products.cost_price` / `selling_price`; they record the exact price at the time of transaction so future price changes never corrupt historical invoices.
2. **Generated stored column (`line_total = quantity * unit_cost/unit_price`):** Computed automatically by the database engine (`GENERATED ALWAYS AS ... STORED`), eliminating update anomalies while speeding up aggregations.
3. **Maintained stock aggregate (`products.stock_qty`):** Kept strictly synchronized with the immutable ledger (`stock_movements`) via line-item triggers. Verified invariant:
   $$\text{products.stock\_qty} = \sum \text{stock\_movements.quantity\_change}$$

---

## 2. Table Specifications (11 Tables)

### 2.1 `users`
Stores authenticated accounts and role-based access control (`admin`, `staff`).

| Column | Type | Constraints | Notes |
| --- | --- | --- | --- |
| `user_id` | `INT UNSIGNED` | PK, `AUTO_INCREMENT` | Surrogate key |
| `full_name` | `VARCHAR(100)` | `NOT NULL` | Display name |
| `email` | `VARCHAR(150)` | `NOT NULL`, `UNIQUE` | Login identifier |
| `password_hash` | `VARCHAR(255)` | `NOT NULL` | Bcrypt hash (never returned by API or logged in `audit_logs`) |
| `role` | `ENUM('admin','staff')` | `NOT NULL`, `DEFAULT 'staff'` | RBAC role |
| `is_active` | `TINYINT(1)` | `NOT NULL`, `DEFAULT 1`, `CHECK (IN (0,1))` | Soft-disable flag |
| `created_at`, `updated_at` | `TIMESTAMP` | `DEFAULT CURRENT_TIMESTAMP` | Audit timestamps |

### 2.2 `categories`
Flat 3NF product category lookup (`category_id` PK, `category_name` UNIQUE, `description`).

### 2.3 `suppliers`
Vendor records (`supplier_id` PK, `company_name` UNIQUE, `contact_name`, `email` UNIQUE, `phone`, `address`, `city`, `country`, `is_active`).

### 2.4 `products`
Master product catalog.

| Column | Type | Constraints | Notes |
| --- | --- | --- | --- |
| `product_id` | `INT UNSIGNED` | PK, `AUTO_INCREMENT` | Surrogate key |
| `sku` | `VARCHAR(50)` | `NOT NULL`, `UNIQUE` | Global Stock Keeping Unit |
| `product_name` | `VARCHAR(150)` | `NOT NULL`, `UNIQUE(product_name, category_id)` | Prevents duplicate names within a category |
| `category_id` | `INT UNSIGNED` | `NOT NULL`, FK -> `categories` (`RESTRICT`/`CASCADE`) | Required classification |
| `supplier_id` | `INT UNSIGNED` | `NULL`, FK -> `suppliers` (`SET NULL`/`CASCADE`) | Optional preferred supplier |
| `unit` | `VARCHAR(30)` | `NOT NULL`, `DEFAULT 'pcs'` | Unit of measure |
| `cost_price`, `selling_price` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (>= 0)` | Exact fixed-point currency |
| `stock_qty` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (>= 0)` | Maintained by triggers |
| `reorder_level` | `INT` | `NOT NULL`, `DEFAULT 10`, `CHECK (>= 0)` | Low-stock alert threshold |
| `is_active` | `TINYINT(1)` | `NOT NULL`, `DEFAULT 1`, `CHECK (IN (0,1))` | Active catalog flag |

### 2.5 `customers`
Customer records (`customer_id` PK, `full_name`, `email` UNIQUE nullable, `phone` UNIQUE, `address`, `city`).

### 2.6 `purchases`
Purchase order headers (`purchase_id` PK, `invoice_number` UNIQUE, `supplier_id` FK `RESTRICT`, `created_by` FK `RESTRICT`, `purchase_date`, `status` ENUM `PENDING|COMPLETED|CANCELLED`, `total_amount` `DECIMAL(12,2) >= 0`, `notes`).

### 2.7 `purchase_items`
Purchase line items (`purchase_item_id` PK, `purchase_id` FK `CASCADE`, `product_id` FK `RESTRICT`, `quantity > 0`, `unit_cost >= 0`, `line_total` `GENERATED STORED`, `UNIQUE(purchase_id, product_id)`).

### 2.8 `sales`
Sales invoice headers (`sale_id` PK, `invoice_number` UNIQUE, `customer_id` FK `RESTRICT` nullable for walk-ins, `created_by` FK `RESTRICT`, `sale_date`, `payment_method` ENUM `CASH|CARD|MOBILE_BANKING|BANK_TRANSFER`, `status` ENUM `COMPLETED|CANCELLED|REFUNDED`, `subtotal`, `discount_amount`, `tax_amount`, `total_amount`, `CHECK (discount_amount <= subtotal)`).

### 2.9 `sale_items`
Sales line items (`sale_item_id` PK, `sale_id` FK `CASCADE`, `product_id` FK `RESTRICT`, `quantity > 0`, `unit_price >= 0`, `line_total` `GENERATED STORED`, `UNIQUE(sale_id, product_id)`).

### 2.10 `stock_movements`
Immutable inventory ledger (`movement_id` `BIGINT UNSIGNED` PK, `product_id` FK `RESTRICT`, `movement_type` ENUM `OPENING|PURCHASE|SALE|ADJUSTMENT|RETURN`, `quantity_change <> 0`, `qty_before >= 0`, `qty_after >= 0`, `reference_type` ENUM `PRODUCT|PURCHASE|SALE|MANUAL`, `reference_id`, `notes`, `created_by` FK `SET NULL`, `created_at`).

### 2.11 `audit_logs`
JSON snapshot audit trail (`audit_id` `BIGINT UNSIGNED` PK, `table_name`, `record_id`, `action` ENUM `INSERT|UPDATE|DELETE`, `old_values` JSON, `new_values` JSON, `changed_by` FK `SET NULL`, `changed_at`).

---

## 3. Stored Procedures vs Triggers Architecture (Zero Duplication)

A common DBMS pitfall is updating `products.stock_qty` in **both** a stored procedure and a trigger, which doubles every stock change. This project enforces a strict **single-source-of-truth** contract:

```mermaid
flowchart LR
    API["Express API / SQL Client"] --> SP["complete_purchase / complete_sale"]
    SP --> TX["START TRANSACTION + SELECT ... FOR UPDATE (asc product_id)"]
    TX --> HDR["INSERT purchases / sales header"]
    HDR --> ITEMS["INSERT purchase_items / sale_items"]
    ITEMS --> TRG["AFTER INSERT Trigger"]
    TRG --> STK["Single UPDATE products.stock_qty"]
    TRG --> MOV["INSERT stock_movements ledger row"]
    TRG --> COMMIT["UPDATE header total & COMMIT (or ROLLBACK on error)"]
```

- **Stored Procedures (`procedures.sql`)** own:
  - Transaction boundaries (`START TRANSACTION`, `COMMIT`, `EXIT HANDLER` with `ROLLBACK`).
  - Pessimistic row locking (`SELECT ... FOR UPDATE`) in **ascending `product_id` order** to prevent deadlocks on concurrent multi-item orders.
  - Business validation (active product, sufficient aggregated stock across the JSON payload, non-negative amounts, discount <= subtotal).
  - Header and line-item insertion + authoritative header total calculation.
- **Triggers (`triggers.sql`)** own:
  - The **single** `products.stock_qty` mutation for completed purchase/sale line items (`trg_purchase_items_after_insert`, `trg_sale_items_after_insert`).
  - Recording matching `stock_movements` ledger entries with exact `qty_before`, `qty_after`, and parent invoice timestamp.
  - Negative-stock defense-in-depth (`trg_products_before_insert`, `trg_products_before_update`, `trg_sale_items_before_insert`).
  - Opening stock (`OPENING`) and direct manual stock adjustment (`ADJUSTMENT`) logging via `@in_inventory_trigger` guard so purchase/sale updates never double-log.
  - JSON audit snapshots in `audit_logs` (explicitly excluding `users.password_hash`).

---

## 4. Views (`views.sql`)

| View | Purpose |
| --- | --- |
| `current_stock_view` | Catalog view joined with category & supplier, cost/retail valuation, unit margin, and `stock_status` (`OUT_OF_STOCK`, `LOW_STOCK`, `IN_STOCK`). |
| `monthly_sales_report` | Completed sales aggregated by `YYYY-MM` with order count, units sold, gross subtotal, discounts, tax, net revenue, and average order value. |
| `top_selling_products` | Product-level completed units sold, revenue, estimated cost, and gross profit. Uses conditional aggregation so cancelled sales never inflate totals. |
| `supplier_purchase_summary` | Per-supplier completed purchase orders, total units supplied, total spend, and latest purchase date. |

---

## 5. Stored Procedures (`procedures.sql`)

| Procedure | Signature Highlights | Transactional? |
| --- | --- | --- |
| `add_product` | Validates inputs & FKs, inserts product, returns `OUT p_product_id`; `OPENING` stock movement fires automatically if `initial_stock > 0`. | Yes |
| `complete_purchase` | Accepts JSON items array, locks products in ascending ID order, inserts header & items, updates `total_amount`, returns `OUT p_purchase_id`. | Yes |
| `complete_sale` | Accepts JSON items array, locks products in ascending ID order, validates stock across payload (including duplicate lines), inserts header & items, validates `discount <= subtotal`, computes totals, returns `OUT p_sale_id`. | Yes |
| `get_product_sales_report` | Takes `(product_id, start_date, end_date)` and returns two result sets: summary metrics and chronological completed sale lines. | Read-only |
| `get_low_stock_products` | Returns active products where `stock_qty <= reorder_level` (or optional override threshold) with shortage quantity and estimated restock cost. | Read-only |

---

## 6. Indexing Strategy & Justification (`indexes.sql`)

| Index | Table & Columns | Why It Is Needed |
| --- | --- | --- |
| `idx_products_name` | `products (product_name)` | Prefix search (`LIKE 'Dell%'`) and default alphabetical catalog sorting |
| `ft_products_search` | `FULLTEXT products (product_name, description)` | Fast natural-language search across product titles and descriptions |
| `idx_products_category_active_price` | `products (category_id, is_active, selling_price)` | Composite index for category pages filtered by active status and sorted by price |
| `idx_products_supplier_active` | `products (supplier_id, is_active)` | Speeds up supplier product lookups |
| `idx_products_active_stock_reorder` | `products (is_active, stock_qty, reorder_level)` | Accelerates low-stock dashboard alerts |
| `idx_purchases_date` | `purchases (purchase_date)` | Chronological purchase listing and date-range filters |
| `idx_purchases_supplier_status_date` | `purchases (supplier_id, status, purchase_date)` | Supplier purchase history by status & date |
| `idx_purchases_status_date` | `purchases (status, purchase_date)` | Completed purchase spend aggregations |
| `idx_sales_date` | `sales (sale_date)` | Chronological sales listing and date-range queries |
| `idx_sales_customer_date` | `sales (customer_id, sale_date)` | Customer order history sorted by date |
| `idx_sales_status_date_total` | `sales (status, sale_date, total_amount)` | Covering-friendly index for monthly revenue reports |
| `idx_sale_items_product_qty` | `sale_items (product_id, quantity, line_total)` | Reverse lookup for top-selling products and product sales reports |
| `idx_purchase_items_product_qty` | `purchase_items (product_id, quantity, line_total)` | Reverse lookup for purchase history by product |
| `idx_movements_product_created` | `stock_movements (product_id, created_at, movement_id)` | Fast per-product chronological stock ledger |
| `idx_movements_reference` | `stock_movements (reference_type, reference_id)` | Trace movements back to a specific sale/purchase invoice |
| `idx_movements_type_created` | `stock_movements (movement_type, created_at)` | Audit filtering by movement type and date |
| `idx_audit_table_record_time` | `audit_logs (table_name, record_id, changed_at)` | Per-record audit timeline |
| `idx_audit_changed_at` | `audit_logs (changed_at)` | System-wide recent audit events |
| `idx_customers_full_name` | `customers (full_name)` | Customer autocomplete search |
| `idx_suppliers_city`, `idx_customers_city` | `suppliers (city)`, `customers (city)` | Regional analytics and city filters |

### Verified `EXPLAIN` Plans (Live MariaDB 13.0.2 Run)

| Query | Chosen Index | Access Type | Rows Scanned |
| --- | --- | --- | --- |
| Products by `category_id = 1 AND is_active = 1 ORDER BY selling_price` | `idx_products_category_active_price` | `ref` | 10 |
| Sales by `customer_id = 5 ORDER BY sale_date DESC` | `idx_sales_customer_date` | `ref` | 5 |
| Stock movements by `product_id = 1 ORDER BY created_at DESC` | `idx_movements_product_created` | `ref` | 19 |

---

## 7. Verified Seed & Invariant Snapshot

Executed cleanly on MariaDB 13.0.2 via `schema.sql` -> `indexes.sql` -> `views.sql` -> `triggers.sql` -> `procedures.sql` -> `seed.sql` -> `tests.sql`:

- `users`: 5 (2 admin, 3 staff, genuine bcrypt hashes)
- `categories`: 10 | `suppliers`: 20 | `products`: 100 | `customers`: 50
- `purchases`: 100 (`purchase_items`: 354)
- `sales`: 200 (`sale_items`: 514)
- `stock_movements`: 864 (auto-populated by triggers!)
- `audit_logs`: 405 (auto-populated by triggers, 0 `password_hash` leaks!)
- **`stock_ledger_mismatches`: `0`**
- **`negative_stock_count`: `0`**
- **Low-stock products:** 13 (including 7 out-of-stock)
