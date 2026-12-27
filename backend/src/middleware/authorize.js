import { ApiError } from '../utils/ApiError.js';

export function authorize(...allowedRoles) {
  return (req, _res, next) => {
    if (!req.user) {
      return next(new ApiError(401, 'Authentication required', { code: 'AUTH_REQUIRED' }));
    }
    if (!allowedRoles.includes(req.user.role)) {
      return next(
        new ApiError(403, `Forbidden: requires role ${allowedRoles.join(' or ')}`, {
          code: 'FORBIDDEN',
        })
      );
    }
    return next();
  };
}
