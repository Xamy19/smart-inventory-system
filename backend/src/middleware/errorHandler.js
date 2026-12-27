import { env } from '../config/env.js';
import { ApiError } from '../utils/ApiError.js';

function mapDatabaseError(err) {
  if (!err) return null;

  switch (err.code) {
    case 'ER_DUP_ENTRY':
      return new ApiError(409, 'Duplicate record: a unique field value already exists', {
        code: 'DUPLICATE_ENTRY',
      });
    case 'ER_NO_REFERENCED_ROW_2':
    case 'ER_NO_REFERENCED_ROW':
      return new ApiError(400, 'Invalid foreign key reference', {
        code: 'FOREIGN_KEY_VIOLATION',
      });
    case 'ER_ROW_IS_REFERENCED_2':
    case 'ER_ROW_IS_REFERENCED':
      return new ApiError(409, 'Cannot delete record because it is referenced by other records', {
        code: 'RECORD_IN_USE',
      });
    case 'ER_CHECK_CONSTRAINT_VIOLATED':
      return new ApiError(400, err.sqlMessage || 'Database check constraint violated', {
        code: 'CHECK_CONSTRAINT_VIOLATED',
      });
    case 'ER_SIGNAL_EXCEPTION': {
      const msg = err.sqlMessage || 'Business rule violation';
      const isConflict = /insufficient stock|duplicate entry/i.test(msg);
      const isNotFound = /not found/i.test(msg);
      const status = isNotFound ? 404 : isConflict ? 409 : 400;
      return new ApiError(status, msg, { code: isConflict ? 'BUSINESS_CONFLICT' : 'SQL_SIGNAL' });
    }
    case 'ER_BAD_FIELD_ERROR':
    case 'ER_TRUNCATED_WRONG_VALUE':
    case 'ER_DATA_TOO_LONG':
      return new ApiError(400, 'Invalid input data format or length', {
        code: err.code,
      });
    default:
      return null;
  }
}

export function notFoundHandler(req, _res, next) {
  next(new ApiError(404, `Route not found: ${req.method} ${req.originalUrl}`, { code: 'NOT_FOUND' }));
}

export function errorHandler(err, _req, res, _next) {
  const mapped = err instanceof ApiError ? err : mapDatabaseError(err);

  if (mapped) {
    const body = {
      success: false,
      message: mapped.message,
      code: mapped.code,
    };
    if (mapped.errors) {
      body.errors = mapped.errors;
    }
    return res.status(mapped.statusCode).json(body);
  }

  // Handle invalid JSON body syntax errors from express.json()
  if (err?.type === 'entity.parse.failed') {
    return res.status(400).json({
      success: false,
      message: 'Malformed JSON request body',
      code: 'INVALID_JSON',
    });
  }

  if (env.nodeEnv !== 'test') {
    console.error('[UnhandledError]', err);
  }

  return res.status(500).json({
    success: false,
    message: env.nodeEnv === 'production' ? 'Internal server error' : err?.message || 'Internal server error',
    code: 'INTERNAL_ERROR',
  });
}
