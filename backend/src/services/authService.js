import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import { pool, withUserConnection } from '../config/db.js';
import { env } from '../config/env.js';
import { ApiError } from '../utils/ApiError.js';

function signToken(user) {
  return jwt.sign(
    {
      sub: user.user_id,
      email: user.email,
      full_name: user.full_name,
      role: user.role,
    },
    env.jwt.secret,
    { expiresIn: env.jwt.expiresIn }
  );
}

export async function registerUser({ full_name, email, password }) {
  const passwordHash = await bcrypt.hash(password, env.bcryptSaltRounds);

  // Public registration always assigns 'staff' role (never self-escalates to 'admin').
  const user = await withUserConnection(null, async (conn) => {
    const [result] = await conn.execute(
      `INSERT INTO users (full_name, email, password_hash, role, is_active)
       VALUES (?, ?, ?, 'staff', 1)`,
      [full_name, email, passwordHash]
    );
    const [rows] = await conn.execute(
      `SELECT user_id, full_name, email, role, is_active, created_at
       FROM users
       WHERE user_id = ?`,
      [result.insertId]
    );
    return rows[0];
  });

  const token = signToken(user);
  return { user, token };
}

export async function loginUser({ email, password }) {
  const [rows] = await pool.execute(
    `SELECT user_id, full_name, email, password_hash, role, is_active, created_at
     FROM users
     WHERE email = ?`,
    [email]
  );

  const user = rows[0];
  if (!user) {
    throw new ApiError(401, 'Invalid email or password', { code: 'INVALID_CREDENTIALS' });
  }
  if (!user.is_active) {
    throw new ApiError(403, 'Account is deactivated. Contact an administrator.', {
      code: 'ACCOUNT_DISABLED',
    });
  }

  const valid = await bcrypt.compare(password, user.password_hash);
  if (!valid) {
    throw new ApiError(401, 'Invalid email or password', { code: 'INVALID_CREDENTIALS' });
  }

  const safeUser = {
    user_id: user.user_id,
    full_name: user.full_name,
    email: user.email,
    role: user.role,
    is_active: user.is_active,
    created_at: user.created_at,
  };
  const token = signToken(safeUser);
  return { user: safeUser, token };
}
