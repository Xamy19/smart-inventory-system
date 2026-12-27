import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';
import { ApiError } from '../utils/ApiError.js';

export function authenticate(req, _res, next) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return next(new ApiError(401, 'Authentication required: missing Bearer token', { code: 'AUTH_REQUIRED' }));
  }

  const token = authHeader.slice(7).trim();
  if (!token) {
    return next(new ApiError(401, 'Authentication required: empty token', { code: 'AUTH_REQUIRED' }));
  }

  try {
    const payload = jwt.verify(token, env.jwt.secret);
    req.user = {
      user_id: payload.sub,
      email: payload.email,
      full_name: payload.full_name,
      role: payload.role,
    };
    return next();
  } catch (err) {
    const msg = err.name === 'TokenExpiredError' ? 'Token has expired' : 'Invalid authentication token';
    return next(new ApiError(401, msg, { code: 'INVALID_TOKEN' }));
  }
}
