export class ApiError extends Error {
  constructor(statusCode, message, { code = null, errors = null } = {}) {
    super(message);
    this.name = 'ApiError';
    this.statusCode = statusCode;
    this.code = code;
    this.errors = errors;
    this.isOperational = true;
  }
}
