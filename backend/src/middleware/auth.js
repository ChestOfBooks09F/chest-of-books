import jwt from 'jsonwebtoken';
import { config } from '../../config/env.js';
import { findOne } from '../../services/store.js';

export async function authenticate(req, res, next) {
  try {
    const token = req.headers.authorization?.startsWith('Bearer ') ? req.headers.authorization.slice(7) : null;
    if (!token) return res.status(401).json({ message: 'Sign in to continue.' });
    const payload = jwt.verify(token, config.jwtSecret);
    const user = await findOne('users', (entry) => entry._id === payload.sub);
    if (!user) return res.status(401).json({ message: 'Your session is no longer valid.' });
    req.user = user;
    return next();
  } catch { return res.status(401).json({ message: 'Your session is invalid or expired.' }); }
}

export function requireAdmin(req, res, next) {
  if (req.user?.role !== 'admin') return res.status(403).json({ message: 'Administrator access is required.' });
  return next();
}
