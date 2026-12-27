import { pool, withUserConnection } from '../config/db.js';
import { generateInvoiceNumber } from '../utils/response.js';

function normalizeMySqlDateTime(input) {
  if (!input) return null;
  const d = new Date(input);
  if (Number.isNaN(d.getTime())) return input;
  return d.toISOString().slice(0, 19).replace('T', ' ');
}

export async function listPurchases({ supplier_id, status, page = 1, limit = 20 } = {}) {
  const conditions = [];
  const params = [];

  if (supplier_id) {
    conditions.push('pu.supplier_id = ?');
    params.push(Number(supplier_id));
  }
  if (status) {
    conditions.push('pu.status = ?');
    params.push(status.toUpperCase());
  }

  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';
  const safeLimit = Math.min(Math.max(Number(limit) || 20, 1), 100);
  const safePage = Math.max(Number(page) || 1, 1);
  const offset = (safePage - 1) * safeLimit;

  const [countRows] = await pool.execute(
    `SELECT COUNT(*) AS total FROM purchases pu ${whereClause}`,
    params
  );

  const [rows] = await pool.execute(
    `SELECT pu.purchase_id, pu.invoice_number, pu.supplier_id, sup.company_name AS supplier_name,
            pu.created_by, u.full_name AS created_by_name, pu.purchase_date, pu.status,
            pu.total_amount, pu.notes,
            COUNT(pi.purchase_item_id) AS item_count,
            COALESCE(SUM(pi.quantity), 0) AS total_units
     FROM purchases pu
     INNER JOIN suppliers sup ON sup.supplier_id = pu.supplier_id
     INNER JOIN users u ON u.user_id = pu.created_by
     LEFT JOIN purchase_items pi ON pi.purchase_id = pu.purchase_id
     ${whereClause}
     GROUP BY pu.purchase_id, pu.invoice_number, pu.supplier_id, sup.company_name,
              pu.created_by, u.full_name, pu.purchase_date, pu.status, pu.total_amount, pu.notes
     ORDER BY pu.purchase_date DESC, pu.purchase_id DESC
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

export async function getPurchaseById(purchaseId) {
  const [headers] = await pool.execute(
    `SELECT pu.*, sup.company_name AS supplier_name, u.full_name AS created_by_name
     FROM purchases pu
     INNER JOIN suppliers sup ON sup.supplier_id = pu.supplier_id
     INNER JOIN users u ON u.user_id = pu.created_by
     WHERE pu.purchase_id = ?`,
    [purchaseId]
  );
  if (headers.length === 0) return null;

  const [items] = await pool.execute(
    `SELECT pi.purchase_item_id, pi.product_id, p.sku, p.product_name,
            pi.quantity, pi.unit_cost, pi.line_total
     FROM purchase_items pi
     INNER JOIN products p ON p.product_id = pi.product_id
     WHERE pi.purchase_id = ?
     ORDER BY pi.purchase_item_id ASC`,
    [purchaseId]
  );

  return {
    ...headers[0],
    items,
  };
}

export async function createPurchase(payload, actorUserId) {
  const invoiceNumber = payload.invoice_number || generateInvoiceNumber('PO');
  const purchaseDate = normalizeMySqlDateTime(payload.purchase_date);

  const purchaseId = await withUserConnection(actorUserId, async (conn) => {
    await conn.execute('SET @new_purchase_id = NULL');
    await conn.execute(
      `CALL complete_purchase(?, ?, ?, ?, ?, ?, @new_purchase_id)`,
      [
        invoiceNumber,
        payload.supplier_id,
        actorUserId,
        purchaseDate,
        payload.notes ?? null,
        JSON.stringify(payload.items),
      ]
    );
    const [[out]] = await conn.execute('SELECT @new_purchase_id AS purchase_id');
    return out.purchase_id;
  });

  return getPurchaseById(purchaseId);
}
