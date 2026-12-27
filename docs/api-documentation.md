# REST API Documentation

**Base URL:** `http://localhost:5000/api`
**Content-Type:** `application/json`
**Authentication:** Bearer JWT (`Authorization: Bearer <token>`)

---

## Response Format

### Success
```json
{
  "success": true,
  "message": "Products retrieved successfully",
  "data": [ ... ],
  "meta": { "page": 1, "limit": 20, "total": 100, "total_pages": 5 }
}
```

### Error
```json
{
  "success": false,
  "message": "Insufficient stock for product_id 5: available 2, requested 10",
  "code": "BUSINESS_CONFLICT"
}
```

Validation errors (`400`) include an `errors` array detailing each invalid field.

---

## Role-Based Access Control (RBAC) Matrix

| Endpoint Group | Method & Path | Roles Allowed |
| --- | --- | --- |
| Health | `GET /health` | Public |
| Auth | `POST /auth/register`, `POST /auth/login` | Public |
| Products | `GET /products`, `GET /products/:id` | `admin`, `staff` |
| Products | `POST /products`, `PUT /products/:id`, `DELETE /products/:id` | `admin` |
| Categories | `GET /categories` | `admin`, `staff` |
| Categories | `POST /categories` | `admin` |
| Suppliers | `GET /suppliers` | `admin`, `staff` |
| Suppliers | `POST /suppliers` | `admin` |
| Customers | `GET /customers`, `POST /customers` | `admin`, `staff` |
| Purchases | `GET /purchases` | `admin`, `staff` |
| Purchases | `POST /purchases` | `admin` |
| Sales | `GET /sales`, `GET /sales/:id`, `POST /sales` | `admin`, `staff` |
| Dashboard | `GET /dashboard/summary`, `/monthly-sales`, `/low-stock` | `admin`, `staff` |

---

## Endpoints

### 1. Authentication

#### `POST /auth/register`
Registers a new **staff** user (public registration never assigns `admin`).
```json
{
  "full_name": "Jane Doe",
  "email": "jane@example.com",
  "password": "StrongPassword@123"
}
```
- `201 Created`: returns `{ user, token }`
- `409 Conflict`: email already exists

#### `POST /auth/login`
```json
{
  "email": "admin@smartinv.local",
  "password": "Admin@1234"
}
```
- `200 OK`: returns `{ user, token }`
- `401 Unauthorized`: invalid credentials

> **Demo Seeded Credentials**
> - Admin: `admin@smartinv.local` / `Admin@1234`
> - Staff: `rakib@smartinv.local` / `Staff@1234`

---

### 2. Products

- `GET /products?search=&category_id=&supplier_id=&low_stock=true&is_active=1&page=1&limit=20`
  Queries `current_stock_view` with prepared statements and pagination.
- `GET /products/:id`
  Returns product details plus the 20 most recent `stock_movements`.
- `POST /products` *(admin)* — calls `CALL add_product(...)`
  ```json
  {
    "sku": "LAP-099",
    "product_name": "Dell XPS 13",
    "category_id": 1,
    "supplier_id": 1,
    "unit": "pcs",
    "cost_price": 950.00,
    "selling_price": 1199.00,
    "initial_stock": 10,
    "reorder_level": 3
  }
  ```
- `PUT /products/:id` *(admin)* — partial update; manual `stock_qty` updates log an `ADJUSTMENT` movement and audit entry.
- `DELETE /products/:id` *(admin)* — deletes unused products; returns `409 Conflict` if referenced by sales, purchases, or stock movements.

---

### 3. Categories, Suppliers, Customers

- `GET /categories` — categories with active product count and units in stock.
- `POST /categories` *(admin)* — `{ category_name, description? }`.
- `GET /suppliers?city=` — backed by `supplier_purchase_summary` view.
- `POST /suppliers` *(admin)* — `{ company_name, contact_name, email, phone, address?, city?, country? }`.
- `GET /customers?search=&city=` — customers with completed order count and total spend.
- `POST /customers` *(admin, staff)* — `{ full_name, email?, phone, address?, city? }`.

---

### 4. Purchases (Transactional)

- `GET /purchases?supplier_id=&status=&page=1&limit=20`
- `POST /purchases` *(admin)* — calls `CALL complete_purchase(...)`
  ```json
  {
    "invoice_number": "PO-2026-9001",
    "supplier_id": 1,
    "notes": "Quarterly restock",
    "items": [
      { "product_id": 1, "quantity": 10, "unit_cost": 775.00 },
      { "product_id": 2, "quantity": 5, "unit_cost": 715.00 }
    ]
  }
  ```
  Locks product rows, inserts purchase + items, triggers increment `products.stock_qty` and record `PURCHASE` stock movements atomically.

---

### 5. Sales (Transactional)

- `GET /sales?customer_id=&status=&start_date=&end_date=&page=1&limit=20`
- `GET /sales/:id` — sale header with full line items.
- `POST /sales` *(admin, staff)* — calls `CALL complete_sale(...)`
  ```json
  {
    "customer_id": 1,
    "payment_method": "CARD",
    "discount_amount": 25.00,
    "tax_amount": 40.00,
    "notes": "In-store invoice",
    "items": [
      { "product_id": 1, "quantity": 2 },
      { "product_id": 11, "quantity": 3, "unit_price": 95.00 }
    ]
  }
  ```
  - `201 Created`: returns completed sale header + line items.
  - `409 Conflict`: insufficient stock or duplicate product line (full rollback performed).
  - `unit_price` is optional; defaults to `products.selling_price`.

---

### 6. Dashboard

- `GET /dashboard/summary` — inventory valuation, stock health counts, sales/purchase totals, entity counts, and top 5 selling products.
- `GET /dashboard/monthly-sales?year=2026` — powered by `monthly_sales_report` view.
- `GET /dashboard/low-stock?threshold=` — powered by `CALL get_low_stock_products(?)`.

---

## HTTP Status Codes Used

| Code | Meaning |
| --- | --- |
| `200` | OK |
| `201` | Created |
| `400` | Validation error, bad FK reference, malformed JSON, or invalid SQL rule |
| `401` | Missing, invalid, or expired JWT / wrong credentials |
| `403` | Authenticated but lacking required role (`admin` vs `staff`) or disabled account |
| `404` | Resource or route not found |
| `409` | Duplicate entry, record in use on delete, or insufficient stock |
| `500` | Unexpected server error |
