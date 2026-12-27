import { pool } from '../config/db.js';

export async function listCustomers({ search, city } = {}) {
  const conditions = [];
  const params = [];

  if (search) {
    conditions.push('(c.full_name LIKE ? OR c.phone LIKE ? OR c.email LIKE ?)');
    const like = `%${search}%`;
    params.push(like, like, like);
  }
  if (city) {
    conditions.push('c.city = ?');
    params.push(city);
  }
  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

  const [rows] = await pool.execute(
    `SELECT c.customer_id, c.full_name, c.email, c.phone, c.address, c.city,
            COUNT(DISTINCT s.sale_id) AS total_orders,
            ROUND(COALESCE(SUM(s.total_amount), 0), 2) AS total_spent,
            MAX(s.sale_date) AS last_order_date,
            c.created_at
     FROM customers c
     LEFT JOIN sales s ON s.customer_id = c.customer_id AND s.status = 'COMPLETED'
     ${whereClause}
     GROUP BY c.customer_id, c.full_name, c.email, c.phone, c.address, c.city, c.created_at
     ORDER BY c.full_name ASC`,
    params
  );
  return rows;
}

export async function createCustomer(payload) {
  const [result] = await pool.execute(
    `INSERT INTO customers (full_name, email, phone, address, city)
     VALUES (?, ?, ?, ?, ?)`,
    [
      payload.full_name,
      payload.email ?? null,
      payload.phone,
      payload.address ?? null,
      payload.city ?? null,
    ]
  );
  const [rows] = await pool.execute(
    `SELECT * FROM customers WHERE customer_id = ?`,
    [result.insertId]
  );
  return rows[0];
}
