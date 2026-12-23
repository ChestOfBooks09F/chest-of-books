import fs from 'node:fs/promises';
import path from 'node:path';
import { AsyncLocalStorage } from 'node:async_hooks';
import { randomUUID } from 'node:crypto';
import mongoose from 'mongoose';
import { config } from '../config/env.js';
import { models } from '../models/index.js';
import { createSeedData } from './seed.js';

const keys = ['users', 'books', 'categories', 'carts', 'wishlists', 'orders', 'reviews'];
const filePath = path.resolve(process.cwd(), config.dataFile);
let demoState;
let writeQueue = Promise.resolve();
let writeChain = Promise.resolve();
const txContext = new AsyncLocalStorage();

const clone = (value) => structuredClone(value);
const txOptions = () => {
  const session = txContext.getStore();
  return session ? { session } : {};
};

// Serializes multi-step business operations (such as checkout). JSON mode uses
// an in-process queue; Mongo mode runs the task in a replica-set transaction so
// stock decrements, order creation, and cart clearing are atomic across processes.
export async function withStoreWrite(task) {
  if (config.storageMode === 'mongodb') {
    const session = await mongoose.startSession();
    try {
      let result;
      await session.withTransaction(async () => {
        result = await txContext.run(session, task);
      });
      return result;
    } finally {
      await session.endSession();
    }
  }
  const result = writeChain.then(task, task);
  writeChain = result.catch(() => undefined);
  return result;
}

async function persist() {
  writeQueue = writeQueue.then(async () => {
    await fs.mkdir(path.dirname(filePath), { recursive: true });
    const tempPath = `${filePath}.tmp`;
    await fs.writeFile(tempPath, JSON.stringify(demoState, null, 2), 'utf8');
    await fs.rename(tempPath, filePath);
  });
  return writeQueue;
}

async function initDemo() {
  if (!config.resetDemoData) {
    try {
      const loaded = JSON.parse(await fs.readFile(filePath, 'utf8'));
      if (keys.every((key) => Array.isArray(loaded[key]))) { demoState = loaded; return; }
    } catch { /* create the first local demo snapshot */ }
  }
  demoState = await createSeedData();
  await persist();
}

export async function connectStore() {
  if (config.storageMode === 'json') { await initDemo(); return { mode: 'demo-json', file: filePath }; }
  if (!config.mongoUri) throw new Error('MONGODB_URI is required when STORAGE_MODE=mongodb.');
  await mongoose.connect(config.mongoUri, {
    serverSelectionTimeoutMS: 10000,
    heartbeatFrequencyMS: 30000,
  });
  for (const key of keys) {
    const Model = models[key];
    if (await Model.countDocuments() === 0) {
      const seed = await createSeedData({ includeDemoUsers: false });
      if (seed[key]?.length) await Model.insertMany(seed[key]);
    }
  }
  return { mode: 'mongodb', file: null };
}

const collection = (name) => {
  if (!keys.includes(name)) throw new Error(`Unknown collection: ${name}`);
  return name;
};

export async function all(name) {
  const key = collection(name);
  if (config.storageMode === 'mongodb') return (await models[key].find({}, null, txOptions()).lean()).map((item) => ({ ...item, _id: String(item._id) }));
  return clone(demoState[key]);
}

export async function byId(name, id) {
  const key = collection(name);
  if (config.storageMode === 'mongodb') {
    const item = await models[key].findById(String(id), null, txOptions()).lean();
    return item ? { ...item, _id: String(item._id) } : null;
  }
  const item = demoState[key].find((entry) => entry._id === String(id));
  return item ? clone(item) : null;
}

export async function findOne(name, predicate) { return (await all(name)).find(predicate) || null; }

export async function insert(name, value) {
  const key = collection(name);
  const item = { _id: value._id || randomUUID(), createdAt: new Date().toISOString(), ...value };
  if (config.storageMode === 'mongodb') {
    await new models[key](item).save(txOptions());
    return item;
  }
  demoState[key].push(item);
  await persist();
  return clone(item);
}

export async function update(name, id, changes) {
  const key = collection(name);
  if (config.storageMode === 'mongodb') {
    const item = await models[key].findByIdAndUpdate(String(id), { $set: changes }, { returnDocument: 'after', runValidators: true, ...txOptions() }).lean();
    return item ? { ...item, _id: String(item._id) } : null;
  }
  const index = demoState[key].findIndex((entry) => entry._id === String(id));
  if (index === -1) return null;
  demoState[key][index] = { ...demoState[key][index], ...clone(changes), _id: String(id), updatedAt: new Date().toISOString() };
  await persist();
  return clone(demoState[key][index]);
}

export async function remove(name, id) {
  const key = collection(name);
  if (config.storageMode === 'mongodb') return Boolean(await models[key].findByIdAndDelete(String(id), txOptions()));
  const index = demoState[key].findIndex((entry) => entry._id === String(id));
  if (index === -1) return false;
  demoState[key].splice(index, 1);
  await persist();
  return true;
}

export function storageInfo() {
  return {
    mode: config.storageMode === 'json' ? 'demo-json' : 'mongodb',
    storageMode: config.storageMode,
    mongoConnected: config.storageMode === 'mongodb' && mongoose.connection.readyState === 1,
  };
}
