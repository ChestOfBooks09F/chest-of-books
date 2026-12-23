import { randomBytes } from 'node:crypto';
import 'dotenv/config';

const requestedMode = String(process.env.STORAGE_MODE || '').trim().toLowerCase();
if (requestedMode && requestedMode !== 'json' && requestedMode !== 'mongodb') {
  throw new Error('STORAGE_MODE must be either "json" or "mongodb".');
}

const legacyDemoMode = process.env.DEMO_MODE === 'true' || (process.env.NODE_ENV !== 'production' && process.env.DEMO_MODE !== 'false');
const storageMode = requestedMode || (legacyDemoMode ? 'json' : 'mongodb');
const demoMode = storageMode === 'json';
const nodeEnv = process.env.NODE_ENV || 'development';

if (nodeEnv === 'production' && storageMode !== 'mongodb') {
  throw new Error('STORAGE_MODE=mongodb is required in production. JSON demo storage is for local development only.');
}
if (storageMode === 'mongodb' && !process.env.MONGODB_URI) {
  throw new Error('MONGODB_URI is required when STORAGE_MODE=mongodb.');
}
if (storageMode === 'mongodb' && !process.env.JWT_SECRET) {
  throw new Error('JWT_SECRET is required when STORAGE_MODE=mongodb.');
}

export const config = {
  port: Number(process.env.PORT || 4000),
  nodeEnv,
  storageMode,
  demoMode,
  mongoUri: process.env.MONGODB_URI || '',
  // Demo mode uses an ephemeral secret so no usable secret is stored in source.
  jwtSecret: process.env.JWT_SECRET || (demoMode ? randomBytes(32).toString('hex') : ''),
  clientOrigins: (process.env.CLIENT_ORIGINS || 'http://localhost:5173,http://localhost:4173').split(',').map((s) => s.trim()).filter(Boolean),
  dataFile: process.env.DATA_FILE || './data/demo-store.json',
  resetDemoData: process.env.RESET_DEMO_DATA === 'true',
  smtpHost: process.env.SMTP_HOST || '',
  smtpPort: Number(process.env.SMTP_PORT || 587),
  smtpSecure: process.env.SMTP_SECURE === 'true',
  smtpUser: process.env.SMTP_USER || '',
  smtpPass: process.env.SMTP_PASS || '',
  mailFrom: process.env.MAIL_FROM || '',
};
config.emailConfigured = Boolean(config.smtpHost && config.smtpUser && config.smtpPass && config.mailFrom);
