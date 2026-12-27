# Entity-Relationship (ER) Diagram

## Smart Inventory & Sales Management System

This ER diagram represents the normalized (3NF) relational schema implemented in [`backend/database/schema.sql`](../backend/database/schema.sql).

```mermaid
erDiagram
    USERS {
        int_unsigned user_id PK
        varchar_100 full_name
        varchar_150 email UK
        varchar_255 password_hash
        enum role "admin | staff"
        tinyint_1 is_active "0 | 1"
        timestamp created_at
        timestamp updated_at
    }

    CATEGORIES {
        int_unsigned category_id PK
        varchar_100 category_name UK
        varchar_255 description
        timestamp created_at
        timestamp updated_at
    }

    SUPPLIERS {
        int_unsigned supplier_id PK
        varchar_150 company_name UK
        varchar_100 contact_name
        varchar_150 email UK
        varchar_30 phone
        varchar_255 address
        varchar_100 city
        varchar_100 country
        tinyint_1 is_active "0 | 1"
        timestamp created_at
        timestamp updated_at
    }

    PRODUCTS {
        int_unsigned product_id PK
        varchar_50 sku UK
        varchar_150 product_name
        int_unsigned category_id FK
        int_unsigned supplier_id FK "nullable"
        text description
        varchar_30 unit
        decimal_12_2 cost_price
        decimal_12_2 selling_price
        int stock_qty ">= 0"
        int reorder_level ">= 0"
        tinyint_1 is_active "0 | 1"
        timestamp created_at
        timestamp updated_at
    }

    CUSTOMERS {
        int_unsigned customer_id PK
        varchar_120 full_name
        varchar_150 email UK "nullable"
        varchar_30 phone UK
        varchar_255 address
        varchar_100 city
        timestamp created_at
        timestamp updated_at
    }

    PURCHASES {
        int_unsigned purchase_id PK
        varchar_50 invoice_number UK
        int_unsigned supplier_id FK
        int_unsigned created_by FK
        datetime purchase_date
        enum status "PENDING | COMPLETED | CANCELLED"
        decimal_12_2 total_amount
        varchar_255 notes
        timestamp created_at
        timestamp updated_at
    }

    PURCHASE_ITEMS {
        int_unsigned purchase_item_id PK
        int_unsigned purchase_id FK
        int_unsigned product_id FK
        int quantity "> 0"
        decimal_12_2 unit_cost
        decimal_12_2 line_total "GENERATED STORED"
    }

    SALES {
        int_unsigned sale_id PK
        varchar_50 invoice_number UK
        int_unsigned customer_id FK "nullable (walk-in)"
        int_unsigned created_by FK
        datetime sale_date
        enum payment_method "CASH | CARD | MOBILE_BANKING | BANK_TRANSFER"
        enum status "COMPLETED | CANCELLED | REFUNDED"
        decimal_12_2 subtotal
        decimal_12_2 discount_amount
        decimal_12_2 tax_amount
        decimal_12_2 total_amount
        varchar_255 notes
        timestamp created_at
        timestamp updated_at
    }

    SALE_ITEMS {
        int_unsigned sale_item_id PK
        int_unsigned sale_id FK
        int_unsigned product_id FK
        int quantity "> 0"
        decimal_12_2 unit_price
        decimal_12_2 line_total "GENERATED STORED"
    }

    STOCK_MOVEMENTS {
        bigint_unsigned movement_id PK
        int_unsigned product_id FK
        enum movement_type "OPENING | PURCHASE | SALE | ADJUSTMENT | RETURN"
        int quantity_change "!= 0"
        int qty_before ">= 0"
        int qty_after ">= 0"
        enum reference_type "PRODUCT | PURCHASE | SALE | MANUAL"
        int_unsigned reference_id
        varchar_255 notes
        int_unsigned created_by FK "nullable"
        timestamp created_at
    }

    AUDIT_LOGS {
        bigint_unsigned audit_id PK
        varchar_64 table_name
        varchar_64 record_id
        enum action "INSERT | UPDATE | DELETE"
        json old_values
        json new_values
        int_unsigned changed_by FK "nullable"
        timestamp changed_at
    }

    CATEGORIES ||--o{ PRODUCTS : "classifies"
    SUPPLIERS |o--o{ PRODUCTS : "preferred supplier for"
    SUPPLIERS ||--o{ PURCHASES : "supplies"
    USERS ||--o{ PURCHASES : "records"
    PURCHASES ||--|{ PURCHASE_ITEMS : "contains"
    PRODUCTS ||--o{ PURCHASE_ITEMS : "restocked via"
    CUSTOMERS |o--o{ SALES : "places"
    USERS ||--o{ SALES : "processes"
    SALES ||--|{ SALE_ITEMS : "contains"
    PRODUCTS ||--o{ SALE_ITEMS : "sold via"
    PRODUCTS ||--o{ STOCK_MOVEMENTS : "tracks ledger for"
    USERS |o--o{ STOCK_MOVEMENTS : "initiates"
    USERS |o--o{ AUDIT_LOGS : "performs"
```

## Cardinality Summary

| Relationship | Cardinality | Optionality | Referential Action (`ON DELETE` / `ON UPDATE`) |
| --- | --- | --- | --- |
| `categories` -> `products` | 1 : N | A category may have 0+ products; every product belongs to 1 category | `RESTRICT` / `CASCADE` |
| `suppliers` -> `products` | 1 : N | Optional preferred supplier per product | `SET NULL` / `CASCADE` |
| `suppliers` -> `purchases` | 1 : N | Every purchase belongs to 1 supplier | `RESTRICT` / `CASCADE` |
| `users` -> `purchases` | 1 : N | Every purchase is recorded by 1 user | `RESTRICT` / `CASCADE` |
| `purchases` -> `purchase_items` | 1 : N | Purchase header contains line items | `CASCADE` / `CASCADE` |
| `products` -> `purchase_items` | 1 : N | A product can appear in many purchases (max once per purchase via `UNIQUE(purchase_id, product_id)`) | `RESTRICT` / `CASCADE` |
| `customers` -> `sales` | 1 : N | Optional customer (`NULL` allowed for walk-in sales) | `RESTRICT` / `CASCADE` |
| `users` -> `sales` | 1 : N | Every sale is processed by 1 user | `RESTRICT` / `CASCADE` |
| `sales` -> `sale_items` | 1 : N | Sale header contains line items | `CASCADE` / `CASCADE` |
| `products` -> `sale_items` | 1 : N | A product can appear in many sales (max once per sale via `UNIQUE(sale_id, product_id)`) | `RESTRICT` / `CASCADE` |
| `products` -> `stock_movements` | 1 : N | Every stock change appends an immutable ledger row | `RESTRICT` / `CASCADE` |
| `users` -> `stock_movements` | 1 : N | Nullable actor (e.g., system/SQL script) | `SET NULL` / `CASCADE` |
| `users` -> `audit_logs` | 1 : N | Nullable actor when modified directly via SQL | `SET NULL` / `CASCADE` |
