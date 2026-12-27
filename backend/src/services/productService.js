import { pool, withUserConnection } from '../config/db.js';
import { ApiError } from '../utils/ApiError.js';

export async function listProducts({ search, category_id, supplier_id, low_stock, is_active, page = 1, limit = 20 }) {
  const conditions = [];
  const params = [];

  if (search) {
    conditions.push('(product_name LIKE ? OR sku LIKE ?)');
    const like = `%${search}%`;
    params.push(like, like);
  }
  if (category_id) {
    conditions.push('category_id = ?');
    params.push(Number(category_id));
  }
  if (supplier_id) {
    conditions.push('supplier_id = ?');
    params.push(Number(supplier_id));
  }
  if (low_stock === 'true' || low_stock === '1') {
    conditions.push('stock_qty <= reorder_level');
  }
  if (is_active === '0' || is_active === '1') {
    conditions.push('is_active = ?');
    params.push(Number(is_active));
  }

  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  const safeLimit = Math.min(Math.max(Number(limit) || 20, 1), 100);
  const safePage = Math.max(Number(page) || 1, 1);
  const offset = (safePage - 1) * safeLimit;

  const [countRows] = await pool.execute(
    `SELECT COUNT(*) AS total FROM current_stock_view ${whereClause}`,
    params
  );
  const total = countRows[0].total;

  // MySQL prepared statements disallow placeholders for LIMIT/OFFSET in some configs; values are validated ints.
  const [rows] = await pool.execute(
    `SELECT * FROM current_stock_view ${whereClause} ORDER BY product_name ASC LIMIT ${safeLimit} OFFSET ${offset}`,
    params
  );

  return {
    items: rows,
    meta: {
      page: safePage,
      limit: safeLimit,
      total,
      total_pages: Math.ceil(total / safeLimit),
    },
  };
}

export async function getProductById(productId) {
  const [rows] = await pool.execute(
    `SELECT p.*, c.category_name, sup.company_name AS supplier_name
     FROM products p
     INNER JOIN categories c ON c.category_id = p.category_id
     LEFT JOIN suppliers sup ON sup.supplier_id = p.supplier_id
     WHERE p.product_id = ?`,
    [productId]
  );

  if (rows.length === 0) {
    throw new ApiError(404, `Product ${productId} not found`, { code: 'NOT_FOUND' });
  }

  const [movements] = await pool.execute(
    `SELECT movement_id, movement_type, quantity_change, qty_before, qty_after,
            reference_type, reference_id, notes, created_by, created_at
     FROM stock_movements
     WHERE product_id = ?
     ORDER BY created_at DESC, movement_id DESC
     LIMIT 20`,
    [productId]
  );

  return {
    ...rows[0],
    recent_movements: movements,
  };
}

export async function createProduct(payload, actorUserId) {
  return withUserConnection(actorUserId, async (conn) => {
    await conn.execute('SET @new_product_id = NULL');
    await conn.execute(
      `CALL add_product(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, @new_product_id)`,
      [
        payload.sku,
        payload.product_name,
        payload.category_id,
        payload.supplier_id ?? null,
        payload.description ?? null,
        payload.unit,
        payload.cost_price,
        payload.selling_price,
        payload.initial_stock,
        payload.reorder_level,
        actorUserId,
      ]
    );
    const [[out]] = await conn.execute('SELECT @new_product_id AS product_id');
    return getProductById(out.product_id);
  });
}

export async function updateProduct(productId, payload, actorUserId) {
  const allowedFields = [
    'sku',
    'product_name',
    'category_id',
    'supplier_id',
    'description',
    'unit',
    'cost_price',
    'selling_price',
    'stock_qty',
    'reorder_level',
    'is_active',
  ];

  const setClauses = [];
  const params = [];
  for (const field of allowedFields) {
    if (Object.prototype.hasOwnProperty.call(payload, field)) {
      setClauses.push(`${field} = ?`);
      params.push(payload[field]);
    }
  }

  await withUserConnection(actorUserId, async (conn) => {
    const [result] = await conn.execute(
      `UPDATE products SET ${setClauses.join(', ')} WHERE product_id = ?`,
      [...params, productId]
    );
    if (result.affectedRows === 0) {
      throw new ApiError(404, `Product ${productId} not found`, { code: 'NOT_FOUND' });
    }
  });

  return getProductById(productId);
}

export async function deleteProduct(productId, actorUserId) {
  await withUserConnection(actorUserId, async (conn) => {
    const [result] = await conn.execute(
      'DELETE FROM products WHERE product_id = ?',
      [productId]
    );
    if (result.affectedRows === 0) {
      throw new ApiError(404, `Product ${productId} not found`, { code: 'NOT_FOUND' });
    }
  });
}
