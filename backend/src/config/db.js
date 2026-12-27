import mysql from 'mysql2/promise';
import { env } from './env.js';

const poolConfig = {
  user: env.db.user,
  password: env.db.password,
  database: env.db.database,
  waitForConnections: true,
  connectionLimit: env.db.connectionLimit,
  queueLimit: 0,
  decimalNumbers: true,
  timezone: 'Z',
};

if (env.db.socketPath) {
  poolConfig.socketPath = env.db.socketPath;
} else {
  poolConfig.host = env.db.host;
  poolConfig.port = env.db.port;
}

export const pool = mysql.createPool(poolConfig);

/**
 * Runs a callback with a dedicated pooled connection tagged with @app_user_id
 * so MySQL audit_logs and stock_movements triggers capture the actor.
 */
export async function withUserConnection(userId, fn) {
  const conn = await pool.getConnection();
  try {
    await conn.execute('SET @app_user_id = ?', [userId ?? null]);
    return await fn(conn);
  } finally {
    try {
      await conn.execute('SET @app_user_id = NULL');
    } catch {
      // Ignore cleanup errors if connection was dropped
    }
    conn.release();
  }
}

export async function testDatabaseConnection() {
  const [rows] = await pool.query('SELECT DATABASE() AS db_name, VERSION() AS version');
  return rows[0];
}
