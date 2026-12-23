// One-time, explicit migration of the preserved demo JSON into MongoDB Atlas.
// Run from backend/ so dotenv loads backend/.env. It never writes to the source JSON file.
import fs from 'node:fs/promises';
import path from 'node:path';
import mongoose from 'mongoose';
import 'dotenv/config';
import { models } from '../src/models/index.js';

const keys = Object.keys(models);
const source = path.resolve(process.argv[2] || './data/demo-store.json');
const targetDb = process.argv[3] || 'chestofbooks';

if (!process.env.MONGODB_URI) throw new Error('MONGODB_URI is required.');
const raw = JSON.parse(await fs.readFile(source, 'utf8'));
if (!keys.every((key) => Array.isArray(raw[key]))) {
  throw new Error('Source JSON is missing one or more ChestOfBooks collections.');
}

await mongoose.connect(process.env.MONGODB_URI, {
  dbName: targetDb,
  serverSelectionTimeoutMS: 15000,
});
await mongoose.connection.db.admin().ping();
console.log(`CONNECTED db=${mongoose.connection.name}`);

for (const key of keys) {
  const existing = await models[key].countDocuments();
  if (existing > 0) {
    console.log(`SKIP ${key}: ${existing} existing documents`);
    continue;
  }
  const docs = raw[key];
  if (docs.length) await models[key].insertMany(docs, { ordered: false });
  await models[key].init();
  console.log(`IMPORT ${key}: ${docs.length}`);
}

const result = {};
for (const key of keys) result[key] = await models[key].countDocuments();
console.log('COUNTS ' + JSON.stringify(result));
await mongoose.disconnect();
console.log('DONE');
