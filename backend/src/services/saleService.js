import { pool, withUserConnection } from '../config/db.js';
import { ApiError } from '../utils/ApiError.js';
import { generateInvoiceNumber } from '../utils/response.js';

function normalizeMySqlDateTime(input) {
  if (!input) return null;
  const d = new Date(input);
  if (Number.isNaN(d.getTime())) return input;
  return d.toISOString().slice(0, 19).replace('T', ' ');
}

export async function listSales({ customer_id, status, start_date, end_date, page = 1, limit = 20 } = {}) {
  const conditions = [];
  const params = [];

  if (customer_id) {
    conditions.push('s.customer_id = ?');
    params.push(Number(customer_id));
  }
  if (status) {
    conditions.push('s.status = ?');
    params.push(status.toUpperCase());
  }
  if (start_date) {
    conditions.push('DATE(s.sale_date) >= ?');
    params.push(start_date);
  }
  if (end_date) {
    conditions.push('DATE(s.sale_date) <= ?');
    params.push(end_date);
  }

  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  const safeLimit = Math.min(Math.max(Number(limit) || 20, 1), 100);
  const safePage = Math.max(Number(page) || 1, 1);
  const offset = (safePage - 1) * safeLimit;

  const [countRows] = await pool.execute(
    `SELECT COUNT(*) AS total FROM sales s ${whereClause}`,
    params
  );

  const [rows] = await pool.execute(
    `SELECT s.sale_id, s.invoice_number, s.customer_id,
            COALESCE(cu.full_name, 'Walk-in Customer') AS customer_name,
            s.created_by, u.full_name AS created_by_name,
            s.sale_date, s.payment_method, s.status,
            s.subtotal, s.discount_amount, s.tax_amount, s.total_amount,
            COUNT(si.sale_item_id) AS item_count,
            COALESCE(SUM(si.quantity), 0) AS total_units
     FROM sales s
     LEFT JOIN customers cu ON cu.customer_id = s.customer_id
     INNER JOIN users u ON u.user_id = s.created_by
     LEFT JOIN sale_items si ON si.sale_id = s.sale_id
     ${whereClause}
     GROUP BY s.sale_id, s.invoice_number, s.customer_id, cu.full_name,
              s.created_by, u.full_name, s.sale_date, s.payment_method,
              s.status, s.subtotal, s.discount_amount, s.tax_amount, s.total_amount
     ORDER BY s.sale_date DESC, s.sale_id DESC
     LIMIT ${safeLimit} OFFSET ${offset}`,
    params
  );

  return {
    items: rows,
    meta: {
      page: safePage,
      limit: safeLimit,
      total: countRows[0].total,
      total_pages: Math.ceil(countRows[0].total / safeLimit),
    },
  };
}

export async function getSaleById(saleId) {
  const [headers] = await pool.execute(
    `SELECT s.*,
            COALESCE(cu.full_name, 'Walk-in Customer') AS customer_name,
            cu.phone AS customer_phone,
            u.full_name AS created_by_name
     FROM sales s
     LEFT JOIN customers cu ON cu.customer_id = s.customer_id
     INNER JOIN users u ON u.user_id = s.created_by
     WHERE s.sale_id = ?`,
    [saleId]
  );

  if (headers.length === 0) {
    throw new ApiError(404, `Sale ${saleId} not found`, { code: 'NOT_FOUND' });
  }

  const [items] = await pool.execute(
    `SELECT si.sale_item_id, si.product_id, p.sku, p.product_name,
            si.quantity, si.unit_price, si.line_total
     FROM sale_items si
     INNER JOIN products p ON p.product_id = si.product_id
     WHERE si.sale_id = ?
     ORDER BY si.sale_item_id ASC`,
    [saleId]
  );

  return {
    ...headers[0],
    items,
  };
}

export async function createSale(payload, actorUserId) {
  const invoiceNumber = payload.invoice_number || generateInvoiceNumber('INV');
  const saleDate = normalizeMySqlDateTime(payload.sale_date);

  const saleId = await withUserConnection(actorUserId, async (conn) => {
    await conn.execute('SET @new_sale_id = NULL');
    await conn.execute(
      `CALL complete_sale(?, ?, ?, ?, ?, ?, ?, ?, ?, @new_sale_id)`,
      [
        invoiceNumber,
        payload.customer_id ?? null,
        actorUserId,
        saleDate,
        payload.payment_method,
        payload.discount_amount ?? 0,
        payload.tax_amount ?? 0,
        payload.notes ?? null,
        JSON.stringify(payload.items),
      ]
    );
    const [[out]] = await conn.execute('SELECT @new_sale_id AS sale_id');
    return out.sale_id;
  });

  return getSaleById(saleId);
}
