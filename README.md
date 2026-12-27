# Smart Inventory & Sales Management System

A database-focused CSE project demonstrating relational schema design (3NF), constraints, views, stored procedures, triggers, ACID transactions with pessimistic locking (`SELECT ... FOR UPDATE`), composite/full-text indexing, query optimization, and a secure Node.js/Express REST API.

> **Day 1 Scope:** Complete database architecture, SQL implementation, realistic seed data, Express.js backend, documentation, and verification tests. (Frontend development is scheduled for later days.)

## Project Structure

```text
smart-inventory-system/
├── backend/
│   ├── database/
│   │   ├── schema.sql        # 11 normalized 3NF tables with PK/FK/UNIQUE/CHECK constraints
│   │   ├── indexes.sql       # Composite, secondary, and FULLTEXT indexes
│   │   ├── views.sql         # 4 analytical/operational SQL views
│   │   ├── triggers.sql      # Stock ledger, negative-stock guards, JSON audit logs
│   │   ├── procedures.sql    # 5 stored procedures (transactional purchase & sale)
│   │   ├── seed.sql          # 5 users, 10 categories, 20 suppliers, 100 products, 50 customers, 100 purchases, 200 sales
│   │   └── tests.sql         # SQL verification, ledger invariant & EXPLAIN checks
│   ├── src/
│   │   ├── config/           # env validation & mysql2 connection pool
│   │   ├── controllers/      # HTTP handlers
│   │   ├── middleware/       # JWT auth, RBAC authorize, zod validation, error handler
│   │   ├── routes/           # Express REST routes (/api/*)
│   │   ├── services/         # Parameterized queries & stored procedure calls
│   │   ├── utils/            # ApiError, asyncHandler, response helpers, zod schemas
│   │   ├── app.js
│   │   └── server.js
│   ├── tests/
│   │   └── api.test.js       # End-to-end API integration test suite
│   ├── .env.example
│   └── package.json
├── docs/
│   ├── er-diagram.md
│   ├── database-documentation.md
│   └── api-documentation.md
└── README.md
```

## Quick Start

### 1. Initialize the Database (MySQL 8.0+ or MariaDB 10.6+)

Run the SQL scripts in order:

```bash
cd smart-inventory-system/backend/database
mysql -u root -p < schema.sql
mysql -u root -p < indexes.sql
mysql -u root -p < views.sql
mysql -u root -p < triggers.sql
mysql -u root -p < procedures.sql
mysql -u root -p < seed.sql
mysql -u root -p --table < tests.sql
```

### 2. Configure and Start the Backend (Node.js 18+)

```bash
cd smart-inventory-system/backend
cp .env.example .env
# Edit .env with your MySQL credentials (or DB_SOCKET_PATH) and a random JWT_SECRET
npm install
npm run dev
```

API listens at `http://localhost:5000/api`.

### 3. Run API Integration Tests

With the server running against a seeded database:

```bash
cd smart-inventory-system/backend
API_BASE_URL=http://localhost:5000/api npm run test:api
```

### Default Demo Accounts

| Role | Email | Password |
| --- | --- | --- |
| `admin` | `admin@smartinv.local` | `Admin@1234` |
| `staff` | `rakib@smartinv.local` | `Staff@1234` |

## Documentation

- [ER Diagram](docs/er-diagram.md)
- [Database Documentation](docs/database-documentation.md)
- [API Documentation](docs/api-documentation.md)
