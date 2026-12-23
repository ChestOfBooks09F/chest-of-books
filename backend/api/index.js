import app from '../src/server.js';
import { connectStore } from '../src/services/store.js';

// Reuse the MongoDB connection across warm invocations on the same instance.
const globalForStore = globalThis;

const handler = async (req, res) => {
  globalForStore.__cobStoreReady = globalForStore.__cobStoreReady || connectStore();
  await globalForStore.__cobStoreReady;
  return app(req, res);
};

export default handler;
