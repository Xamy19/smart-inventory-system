import { pool } from '../config/db.js';

export async function listCategories() {
  const [rows] = await pool.execute(
    `SELECT c.category_id, c.category_name, c.description,
            COUNT(p.product_id) AS product_count,
            COALESCE(SUM(p.stock_qty), 0) AS total_units_in_stock,
            c.created_at, c.updated_at
     FROM categories c
     LEFT JOIN products p ON p.category_id = c.category_id AND p.is_active = 1
     GROUP BY c.category_id, c.category_name, c.description, c.created_at, c.updated_at
     ORDER BY c.category_name ASC`
  );
  return rows;
}

export async function createCategory({ category_name, description = null }) {
  const [result] = await pool.execute(
    `INSERT INTO categories (category_name, description) VALUES (?, ?)`,
    [category_name, description]
  );
  const [rows] = await pool.execute(
    `SELECT category_id, category_name, description, created_at, updated_at
     FROM categories WHERE category_id = ?`,
    [result.insertId]
  );
  return rows[0];
}
