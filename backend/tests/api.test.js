/**
 * End-to-end API integration tests (uses Node 18+ built-in fetch).
 * Requires a running API server connected to a seeded smart_inventory_db.
 *
 * Usage:
 *   API_BASE_URL=http://localhost:5000/api npm run test:api
 */
import assert from 'node:assert/strict';

const BASE = process.env.API_BASE_URL || 'http://localhost:5000/api';

let passed = 0;
let failed = 0;

async function req(method, path, { token, body } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(`${BASE}${path}`, {
    method,
    headers,
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  const json = await res.json().catch(() => ({}));
  return { status: res.status, json };
}

async function test(name, fn) {
  try {
    await fn();
    passed += 1;
    console.log(`[PASS] ${name}`);
  } catch (err) {
    failed += 1;
    console.error(`[FAIL] ${name}: ${err.message}`);
  }
}

async function main() {
  let adminToken;
  let staffToken;
  let createdProductId;
  let createdSaleId;
  const suffix = Date.now();

  await test('Health check returns 200', async () => {
    const { status, json } = await req('GET', '/health');
    assert.equal(status, 200);
    assert.equal(json.success, true);
  });

  await test('Unauthorized access to /products returns 401', async () => {
    const { status, json } = await req('GET', '/products');
    assert.equal(status, 401);
    assert.equal(json.success, false);
  });

  await test('Invalid JWT returns 401', async () => {
    const { status } = await req('GET', '/products', { token: 'bad.jwt.token' });
    assert.equal(status, 401);
  });

  await test('Login with wrong password returns 401', async () => {
    const { status } = await req('POST', '/auth/login', {
      body: { email: 'admin@smartinv.local', password: 'WrongPassword!' },
    });
    assert.equal(status, 401);
  });

  await test('Admin login succeeds and returns JWT without password_hash', async () => {
    const { status, json } = await req('POST', '/auth/login', {
      body: { email: 'admin@smartinv.local', password: 'Admin@1234' },
    });
    assert.equal(status, 200);
    assert.equal(json.data.user.role, 'admin');
    assert.equal(json.data.user.password_hash, undefined);
    assert.ok(json.data.token);
    adminToken = json.data.token;
  });

  await test('Staff login succeeds', async () => {
    const { status, json } = await req('POST', '/auth/login', {
      body: { email: 'rakib@smartinv.local', password: 'Staff@1234' },
    });
    assert.equal(status, 200);
    assert.equal(json.data.user.role, 'staff');
    staffToken = json.data.token;
  });

  await test('Staff registration assigns staff role', async () => {
    const { status, json } = await req('POST', '/auth/register', {
      body: {
        full_name: 'API Test Staff',
        email: `apitest.${suffix}@example.com`,
        password: 'TestPassword@123',
      },
    });
    assert.equal(status, 201);
    assert.equal(json.data.user.role, 'staff');
    assert.ok(json.data.token);
  });

  await test('RBAC: staff forbidden from POST /products (403)', async () => {
    const { status } = await req('POST', '/products', {
      token: staffToken,
      body: {
        sku: `RBAC-${suffix}`,
        product_name: 'Forbidden Product',
        category_id: 1,
        cost_price: 10,
        selling_price: 20,
      },
    });
    assert.equal(status, 403);
  });

  await test('Admin creates product via POST /products (add_product SP)', async () => {
    const { status, json } = await req('POST', '/products', {
      token: adminToken,
      body: {
        sku: `API-${suffix}`,
        product_name: `API Test Item ${suffix}`,
        category_id: 1,
        supplier_id: 1,
        unit: 'pcs',
        cost_price: 50,
        selling_price: 80,
        initial_stock: 10,
        reorder_level: 5,
      },
    });
    assert.equal(status, 201);
    assert.equal(json.data.stock_qty, 10);
    assert.equal(json.data.recent_movements[0].movement_type, 'OPENING');
    createdProductId = json.data.product_id;
  });

  await test('Duplicate SKU rejected with 409', async () => {
    const { status } = await req('POST', '/products', {
      token: adminToken,
      body: {
        sku: `API-${suffix}`,
        product_name: `Another Item ${suffix}`,
        category_id: 1,
        cost_price: 50,
        selling_price: 80,
      },
    });
    assert.equal(status, 409);
  });

  await test('Invalid category_id rejected with 400', async () => {
    const { status } = await req('POST', '/products', {
      token: adminToken,
      body: {
        sku: `BADFK-${suffix}`,
        product_name: `Bad FK Item ${suffix}`,
        category_id: 999999,
        cost_price: 50,
        selling_price: 80,
      },
    });
    assert.equal(status, 400);
  });

  await test('Purchase succeeds via POST /purchases and increases stock (10 + 20 = 30)', async () => {
    const { status, json } = await req('POST', '/purchases', {
      token: adminToken,
      body: {
        supplier_id: 1,
        notes: 'API test restock',
        items: [{ product_id: createdProductId, quantity: 20, unit_cost: 52.5 }],
      },
    });
    assert.equal(status, 201);
    assert.equal(json.data.total_amount, 1050);

    const prod = await req('GET', `/products/${createdProductId}`, { token: adminToken });
    assert.equal(prod.json.data.stock_qty, 30);
  });

  await test('Sale succeeds via POST /sales and decreases stock (30 - 6 = 24)', async () => {
    const { status, json } = await req('POST', '/sales', {
      token: staffToken,
      body: {
        customer_id: 1,
        payment_method: 'CARD',
        discount_amount: 10,
        tax_amount: 5,
        items: [{ product_id: createdProductId, quantity: 6 }],
      },
    });
    assert.equal(status, 201);
    assert.equal(json.data.subtotal, 480);
    assert.equal(json.data.total_amount, 475);
    createdSaleId = json.data.sale_id;

    const prod = await req('GET', `/products/${createdProductId}`, { token: staffToken });
    assert.equal(prod.json.data.stock_qty, 24);
    assert.equal(prod.json.data.recent_movements[0].movement_type, 'SALE');
  });

  await test('GET /sales/:id returns sale header and items', async () => {
    const { status, json } = await req('GET', `/sales/${createdSaleId}`, { token: staffToken });
    assert.equal(status, 200);
    assert.equal(json.data.items.length, 1);
  });

  await test('Insufficient stock sale rejected with 409 and stock stays 24', async () => {
    const { status, json } = await req('POST', '/sales', {
      token: staffToken,
      body: {
        customer_id: 1,
        items: [{ product_id: createdProductId, quantity: 999 }],
      },
    });
    assert.equal(status, 409);
    assert.match(json.message, /insufficient stock/i);

    const prod = await req('GET', `/products/${createdProductId}`, { token: staffToken });
    assert.equal(prod.json.data.stock_qty, 24);
  });

  await test('Dashboard endpoints return summary, monthly-sales, and low-stock', async () => {
    const sum = await req('GET', '/dashboard/summary', { token: staffToken });
    assert.equal(sum.status, 200);
    assert.ok(sum.json.data.sales.total_completed_sales >= 1);

    const ms = await req('GET', '/dashboard/monthly-sales', { token: staffToken });
    assert.equal(ms.status, 200);
    assert.ok(Array.isArray(ms.json.data) && ms.json.data.length > 0);

    const ls = await req('GET', '/dashboard/low-stock', { token: staffToken });
    assert.equal(ls.status, 200);
    assert.ok(Array.isArray(ls.json.data));
  });

  console.log(`\nAPI Integration Tests Summary: ${passed} passed, ${failed} failed`);
  process.exit(failed === 0 ? 0 : 1);
}

main();
