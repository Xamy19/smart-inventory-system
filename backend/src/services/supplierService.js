import { pool } from '../config/db.js';

export async function listSuppliers({ city } = {}) {
  const conditions = [];
  const params = [];

  if (city) {
    conditions.push('city = ?');
    params.push(city);
  }
  const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

  const [rows] = await pool.execute(
    `SELECT * FROM supplier_purchase_summary ${whereClause} ORDER BY company_name ASC`,
    params
  );
  return rows;
}

export async function createSupplier(payload) {
  const [result] = await pool.execute(
    `INSERT INTO suppliers (company_name, contact_name, email, phone, address, city, country, is_active)
     VALUES (?, ?, ?, ?, ?, ?, ?, 1)`,
    [
      payload.company_name,
      payload.contact_name,
      payload.email,
      payload.phone,
      payload.address ?? null,
      payload.city ?? null,
      payload.country,
    ]
  );
  const [rows] = await pool.execute(
    `SELECT * FROM suppliers WHERE supplier_id = ?`,
    [result.insertId]
  );
  return rows[0];
}
