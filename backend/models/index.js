import mongoose from 'mongoose';

const definitions = ['users', 'books', 'categories', 'carts', 'wishlists', 'orders', 'reviews'];
const schemas = {
  users: new mongoose.Schema({ _id: { type: String }, name: { type: String, required: true, minlength: 2 }, email: { type: String, required: true, unique: true, lowercase: true, trim: true }, passwordHash: { type: String, required: true }, role: { type: String, enum: ['customer', 'admin'], default: 'customer' }, addresses: [{ type: mongoose.Schema.Types.Mixed }] }, { strict: false, timestamps: true, versionKey: false }),
  books: new mongoose.Schema({ _id: { type: String }, title: { type: String, required: true, trim: true }, author: { type: String, required: true, trim: true }, category: { type: String, required: true }, publisher: { type: String, trim: true, default: '' }, isbn: { type: String, trim: true, default: '' }, price: { type: Number, required: true, min: 0 }, stock: { type: Number, required: true, min: 0 } }, { strict: false, timestamps: true, versionKey: false }),
  categories: new mongoose.Schema({ _id: { type: String }, name: { type: String, required: true, unique: true, trim: true }, slug: { type: String, required: true } }, { strict: false, timestamps: true, versionKey: false }),
  carts: new mongoose.Schema({ _id: { type: String }, userId: { type: String, required: true, unique: true }, items: [{ type: mongoose.Schema.Types.Mixed }] }, { strict: false, timestamps: true, versionKey: false }),
  wishlists: new mongoose.Schema({ _id: { type: String }, userId: { type: String, required: true, unique: true }, items: [{ type: String }] }, { strict: false, timestamps: true, versionKey: false }),
  orders: new mongoose.Schema({ _id: { type: String }, orderNumber: { type: String, required: true, unique: true }, userId: { type: String, required: true, index: true }, idempotencyKey: { type: String, trim: true, default: '' }, items: [{ type: mongoose.Schema.Types.Mixed }], total: { type: Number, required: true, min: 0 }, status: { type: String, required: true } }, { strict: false, timestamps: true, versionKey: false }),
  reviews: new mongoose.Schema({ _id: { type: String }, bookId: { type: String, required: true }, userId: { type: String, required: true }, rating: { type: Number, required: true, min: 1, max: 5 }, body: { type: String, required: true }, likes: [{ type: String }] }, { strict: false, timestamps: true, versionKey: false }),
};
schemas.reviews.index({ bookId: 1, userId: 1 }, { unique: true });
schemas.orders.index({ userId: 1, idempotencyKey: 1 }, { unique: true, partialFilterExpression: { idempotencyKey: { $gt: '' } } });
export const models = Object.fromEntries(definitions.map((name) => [name, mongoose.models[name] || mongoose.model(name, schemas[name], name)]));
