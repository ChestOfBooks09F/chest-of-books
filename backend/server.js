import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import mongoose from 'mongoose';
import { config } from './config/env.js';
import { connectStore } from './services/store.js';
import { router } from './routes/api.js';
import { errorHandler, notFound } from './middleware/errors.js';

const app = express();
app.disable('x-powered-by');
app.use(helmet());
app.use(cors({ origin(origin, callback) {
  if (!origin || config.clientOrigins.includes(origin) || config.nodeEnv !== 'production') return callback(null, true);
  return callback(new Error('Origin is not allowed by CORS.'));
}, credentials: false }));
app.use(express.json({ limit: '1mb' }));
app.use('/api', router);
app.use(notFound);
app.use(errorHandler);

const start = async () => {
  const storage = await connectStore();
  const server = app.listen(config.port, '0.0.0.0', () => {
    console.log(`ChestOfBooks API listening on port ${config.port} (${storage.mode})`);
  });
  const close = async () => {
    server.close(async () => {
      if (config.storageMode === 'mongodb') await mongoose.disconnect();
      process.exit(0);
    });
  };
  process.on('SIGINT', close);
  process.on('SIGTERM', close);
};

// On Vercel the Express app is exported as a serverless function (api/index.js)
// instead of listening on a port.
if (process.env.NODE_ENV !== 'test' && !process.env.VERCEL) start().catch((error) => { console.error(error); process.exit(1); });

export default app;
