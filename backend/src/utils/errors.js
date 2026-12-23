export class HttpError extends Error {
  constructor(status, message) { super(message); this.status = status; }
}

export function requireValue(value, message) {
  if (value === undefined || value === null || value === '') throw new HttpError(400, message);
  return value;
}

export function asyncHandler(handler) {
  return (req, res, next) => Promise.resolve(handler(req, res, next)).catch(next);
}

export const cleanUser = (user) => {
  if (!user) return null;
  const { passwordHash, resetToken, ...safe } = user;
  return safe;
};
