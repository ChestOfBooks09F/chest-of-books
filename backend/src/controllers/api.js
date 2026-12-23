import { randomBytes, randomUUID } from 'node:crypto';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import nodemailer from 'nodemailer';
import { config } from '../../config/env.js';
import { all, byId, findOne, insert, remove, update, withStoreWrite } from '../../services/store.js';
import { cleanUser, HttpError, requireValue } from '../utils/errors.js';
import { validateAddress, validateBook, validateQuantity } from '../validators/inputs.js';

const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const trim = (value) => typeof value === 'string' ? value.trim() : '';
const normalizeEmail = (value) => trim(value).toLowerCase();
const makeToken = (user) => jwt.sign({ sub: user._id, role: user.role }, config.jwtSecret, { expiresIn: '7d' });
const authPayload = (user) => ({ token: makeToken(user), user: cleanUser(user) });

async function getOrCreateCart(userId) {
  let cart = await findOne('carts', (item) => item.userId === userId);
  if (!cart) cart = await insert('carts', { userId, items: [] });
  return cart;
}

async function cartView(userId) {
  const cart = await getOrCreateCart(userId);
  const items = [];
  for (const line of cart.items || []) {
    const book = await byId('books', line.bookId);
    if (book) items.push({ itemId: line.itemId, quantity: line.quantity, book, lineTotal: book.price * line.quantity });
  }
  return { items, subtotal: items.reduce((sum, item) => sum + item.lineTotal, 0), total: items.reduce((sum, item) => sum + item.lineTotal, 0), paymentMethod: 'Cash on Delivery' };
}

export const health = async (req, res) => res.json({ status: 'ok', service: 'chestofbooks-api', time: new Date().toISOString() });

export const register = async (req, res) => {
  const name = trim(req.body.name), email = normalizeEmail(req.body.email), password = String(req.body.password || '');
  if (name.length < 2) throw new HttpError(400, 'Enter your name.');
  if (!emailPattern.test(email)) throw new HttpError(400, 'Enter a valid email address.');
  if (password.length < 8) throw new HttpError(400, 'Password must contain at least 8 characters.');
  if (await findOne('users', (item) => item.email === email)) throw new HttpError(409, 'An account with this email already exists.');
  const user = await insert('users', { name, email, passwordHash: await bcrypt.hash(password, 12), role: 'customer', addresses: [] });
  res.status(201).json(authPayload(user));
};

export const login = async (req, res) => {
  const email = normalizeEmail(req.body.email), password = String(req.body.password || '');
  const user = await findOne('users', (item) => item.email === email);
  if (!user || !(await bcrypt.compare(password, user.passwordHash))) throw new HttpError(401, 'Email or password is incorrect.');
  res.json(authPayload(user));
};

export const logout = async (req, res) => res.json({ message: 'Signed out. Remove the saved token from this device.' });
export const me = async (req, res) => res.json({ user: cleanUser(req.user) });

export const forgotPassword = async (req, res) => {
  const email = normalizeEmail(req.body.email);
  const user = await findOne('users', (item) => item.email === email);
  const response = { message: 'If this email is registered, password reset instructions are available.', deliveryConfigured: config.emailConfigured };
  if (user && (config.emailConfigured || config.demoMode)) {
    const token = randomBytes(24).toString('hex');
    await update('users', user._id, { resetToken: token, resetExpiresAt: Date.now() + 30 * 60 * 1000 });
    if (config.emailConfigured) {
      const transporter = nodemailer.createTransport({ host: config.smtpHost, port: config.smtpPort, secure: config.smtpSecure, auth: { user: config.smtpUser, pass: config.smtpPass } });
      await transporter.sendMail({ from: config.mailFrom, to: user.email, subject: 'ChestOfBooks password reset', text: `Use this one-time reset token in the ChestOfBooks app within 30 minutes:\n\n${token}\n\nIf you did not request this change, ignore this email.` });
    } else if (config.demoMode) response.demoResetToken = token;
  }
  res.json(response);
};

export const resetPassword = async (req, res) => {
  const token = trim(req.body.token), password = String(req.body.password || '');
  if (password.length < 8) throw new HttpError(400, 'Password must contain at least 8 characters.');
  const user = await findOne('users', (item) => item.resetToken === token && Number(item.resetExpiresAt) > Date.now());
  if (!user) throw new HttpError(400, 'Reset token is invalid or expired.');
  await update('users', user._id, { passwordHash: await bcrypt.hash(password, 12), resetToken: null, resetExpiresAt: null });
  res.json({ message: 'Password updated. You can sign in with your new password.' });
};

export const getProfile = async (req, res) => res.json({ user: cleanUser(req.user) });
export const patchProfile = async (req, res) => {
  const changes = {};
  if (req.body.name !== undefined) {
    const name = trim(req.body.name); if (name.length < 2) throw new HttpError(400, 'Name must contain at least 2 characters.'); changes.name = name;
  }
  if (req.body.email !== undefined) {
    const email = normalizeEmail(req.body.email); if (!emailPattern.test(email)) throw new HttpError(400, 'Enter a valid email address.');
    const duplicate = await findOne('users', (item) => item.email === email && item._id !== req.user._id); if (duplicate) throw new HttpError(409, 'That email is already in use.'); changes.email = email;
  }
  const user = await update('users', req.user._id, changes);
  res.json({ user: cleanUser(user) });
};

export const listAddresses = async (req, res) => res.json({ addresses: req.user.addresses || [] });
export const addAddress = async (req, res) => {
  const address = cleanAddress(req.body);
  const addresses = [...(req.user.addresses || []), { _id: randomUUID(), ...address }];
  await update('users', req.user._id, { addresses });
  res.status(201).json({ addresses });
};
const cleanAddress = validateAddress;
export const patchAddress = async (req, res) => {
  const list = [...(req.user.addresses || [])], i = list.findIndex((a) => a._id === req.params.id);
  if (i < 0) throw new HttpError(404, 'Address not found.');
  list[i] = { ...list[i], ...cleanAddress({ ...list[i], ...req.body }) };
  await update('users', req.user._id, { addresses: list }); res.json({ addresses: list });
};
export const deleteAddress = async (req, res) => {
  const list = (req.user.addresses || []).filter((a) => a._id !== req.params.id);
  if (list.length === (req.user.addresses || []).length) throw new HttpError(404, 'Address not found.');
  await update('users', req.user._id, { addresses: list }); res.json({ addresses: list });
};

export const listBooks = async (req, res) => {
  let books = await all('books');
  const query = trim(req.query.q || req.query.search).toLowerCase();
  if (query) books = books.filter((b) => `${b.title} ${b.author} ${b.category}`.toLowerCase().includes(query));
  if (req.query.category) books = books.filter((b) => b.category.toLowerCase() === String(req.query.category).toLowerCase());
  if (req.query.author) books = books.filter((b) => b.author.toLowerCase() === String(req.query.author).toLowerCase());
  if (req.query.inStock === 'true') books = books.filter((b) => b.stock > 0);
  if (req.query.featured === 'true') books = books.filter((b) => b.featured);
  const sort = String(req.query.sort || 'popular');
  const sorts = { price_asc: (a, b) => a.price - b.price, price_desc: (a, b) => b.price - a.price, newest: (a, b) => String(b.releaseDate).localeCompare(String(a.releaseDate)), popular: (a, b) => (b.popularity || b.rating || 0) - (a.popularity || a.rating || 0), rating: (a, b) => b.rating - a.rating, title: (a, b) => a.title.localeCompare(b.title) };
  books.sort(sorts[sort] || sorts.popular);
  const page = Math.max(1, Number(req.query.page) || 1), limit = Math.min(100, Math.max(1, Number(req.query.limit) || 100));
  res.json({ books: books.slice((page - 1) * limit, page * limit), total: books.length, page, limit });
};
export const getBook = async (req, res) => { const book = await byId('books', req.params.id); if (!book) throw new HttpError(404, 'Book not found.'); res.json({ book }); };
export const listCategories = async (req, res) => res.json({ categories: await all('categories') });
export const listAuthors = async (req, res) => { const books = await all('books'); res.json({ authors: [...new Set(books.map((b) => b.author))].sort() }); };

export const getReviews = async (req, res) => {
  const reviews = (await all('reviews')).filter((r) => r.bookId === req.params.id).sort((a, b) => String(b.createdAt).localeCompare(String(a.createdAt)));
  const averageRating = reviews.length ? Number((reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length).toFixed(1)) : 0;
  res.json({ reviews, averageRating, total: reviews.length });
};
export const addReview = async (req, res) => {
  const book = await byId('books', req.params.id); if (!book) throw new HttpError(404, 'Book not found.');
  const rating = Number(req.body.rating), body = trim(req.body.body);
  if (!Number.isInteger(rating) || rating < 1 || rating > 5) throw new HttpError(400, 'Rating must be between 1 and 5.');
  if (body.length < 3 || body.length > 2000) throw new HttpError(400, 'Review must contain between 3 and 2,000 characters.');
  const existing = await findOne('reviews', (r) => r.bookId === book._id && r.userId === req.user._id);
  if (existing) throw new HttpError(409, 'You have already reviewed this book.');
  const review = await insert('reviews', { bookId: book._id, userId: req.user._id, userName: req.user.name, rating, body, likes: [], createdAt: new Date().toISOString() });
  const reviews = (await all('reviews')).filter((r) => r.bookId === book._id);
  await update('books', book._id, { rating: Number((reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length).toFixed(1)), reviewCount: reviews.length });
  res.status(201).json({ review });
};
export const toggleReviewLike = async (req, res) => {
  const review = await byId('reviews', req.params.id); if (!review) throw new HttpError(404, 'Review not found.');
  const likes = review.likes || [], hasLiked = likes.includes(req.user._id);
  const updated = await update('reviews', review._id, { likes: hasLiked ? likes.filter((id) => id !== req.user._id) : [...likes, req.user._id] });
  res.json({ review: updated, liked: !hasLiked });
};

export const getCart = async (req, res) => res.json(await cartView(req.user._id));
export const addCartItem = async (req, res) => {
  const bookId = trim(req.body.bookId), quantity = validateQuantity(req.body.quantity === undefined ? 1 : req.body.quantity);
  const book = await byId('books', bookId); if (!book) throw new HttpError(404, 'Book not found.');
  const cart = await getOrCreateCart(req.user._id), items = [...(cart.items || [])], index = items.findIndex((item) => item.bookId === bookId);
  const nextQuantity = (index >= 0 ? items[index].quantity : 0) + quantity;
  if (book.stock < nextQuantity) throw new HttpError(409, `Only ${book.stock} copies are currently available.`);
  if (index >= 0) items[index] = { ...items[index], quantity: nextQuantity };
  else items.push({ itemId: randomUUID(), bookId, quantity });
  await update('carts', cart._id, { items }); res.status(201).json(await cartView(req.user._id));
};
export const patchCartItem = async (req, res) => {
  const quantity = validateQuantity(req.body.quantity);
  const cart = await getOrCreateCart(req.user._id), items = [...(cart.items || [])], index = items.findIndex((item) => item.itemId === req.params.itemId);
  if (index < 0) throw new HttpError(404, 'Cart item not found.');
  const book = await byId('books', items[index].bookId); if (!book) throw new HttpError(404, 'Book not found.');
  if (quantity > book.stock) throw new HttpError(409, `Only ${book.stock} copies are currently available.`);
  items[index].quantity = quantity; await update('carts', cart._id, { items }); res.json(await cartView(req.user._id));
};
export const deleteCartItem = async (req, res) => {
  const cart = await getOrCreateCart(req.user._id), items = (cart.items || []).filter((item) => item.itemId !== req.params.itemId);
  if (items.length === (cart.items || []).length) throw new HttpError(404, 'Cart item not found.');
  await update('carts', cart._id, { items }); res.json(await cartView(req.user._id));
};

export const getWishlist = async (req, res) => {
  const wishlist = await findOne('wishlists', (item) => item.userId === req.user._id) || { items: [] };
  const books = (await Promise.all((wishlist.items || []).map((id) => byId('books', id)))).filter(Boolean);
  res.json({ books });
};
export const addWishlist = async (req, res) => {
  const book = await byId('books', req.params.bookId); if (!book) throw new HttpError(404, 'Book not found.');
  let wishlist = await findOne('wishlists', (item) => item.userId === req.user._id);
  if (!wishlist) wishlist = await insert('wishlists', { userId: req.user._id, items: [] });
  if (!(wishlist.items || []).includes(book._id)) wishlist = await update('wishlists', wishlist._id, { items: [...wishlist.items, book._id] });
  res.status(201).json({ bookIds: wishlist.items });
};
export const deleteWishlist = async (req, res) => {
  const wishlist = await findOne('wishlists', (item) => item.userId === req.user._id);
  if (!wishlist) return res.json({ bookIds: [] });
  const items = (wishlist.items || []).filter((id) => id !== req.params.bookId);
  await update('wishlists', wishlist._id, { items }); res.json({ bookIds: items });
};

const statuses = ['Pending', 'Confirmed', 'Processing', 'Shipped', 'Out for Delivery', 'Delivered', 'Cancelled'];
export const createOrder = async (req, res) => {
  const idempotencyKey = trim(req.get('Idempotency-Key') || req.body.idempotencyKey || '');
  if (idempotencyKey.length > 100) throw new HttpError(400, 'Idempotency key must be 100 characters or fewer.');
  const result = await withStoreWrite(async () => {
    if (idempotencyKey) {
      const existing = await findOne('orders', (o) => o.userId === req.user._id && o.idempotencyKey === idempotencyKey);
      if (existing) return { order: existing, replayed: true };
    }
    const cart = await getOrCreateCart(req.user._id); if (!(cart.items || []).length) throw new HttpError(400, 'Your cart is empty.');
    const address = (req.user.addresses || []).find((item) => item._id === req.body.addressId) || (req.body.address ? cleanAddress(req.body.address) : null);
    if (!address) throw new HttpError(400, 'Select or add a shipping address.');
    if (req.body.paymentMethod && req.body.paymentMethod !== 'Cash on Delivery') throw new HttpError(400, 'Cash on Delivery is the only supported payment method.');
    const orderLines = [];
    for (const line of cart.items) {
      const book = await byId('books', line.bookId);
      if (!book || book.stock < line.quantity) throw new HttpError(409, `${book?.title || 'A selected book'} no longer has enough stock.`);
      orderLines.push({ bookId: book._id, title: book.title, author: book.author, publisher: book.publisher || '', isbn: book.isbn || '', coverUrl: book.coverUrl, unitPrice: book.price, quantity: line.quantity, lineTotal: book.price * line.quantity });
    }
    for (const line of orderLines) {
      const book = await byId('books', line.bookId);
      await update('books', line.bookId, { stock: book.stock - line.quantity });
    }
    const total = orderLines.reduce((sum, line) => sum + line.lineTotal, 0);
    const created = await insert('orders', { orderNumber: `COB-${Date.now().toString(36).toUpperCase()}-${randomBytes(2).toString('hex').toUpperCase()}`, userId: req.user._id, idempotencyKey, customerName: req.user.name, customerEmail: req.user.email, address, paymentMethod: 'Cash on Delivery', items: orderLines, subtotal: total, deliveryFee: 0, total, status: 'Pending', statusHistory: [{ status: 'Pending', at: new Date().toISOString() }] });
    await update('carts', cart._id, { items: [] });
    return { order: created, replayed: false };
  });
  res.status(result.replayed ? 200 : 201).json({ order: result.order });
};
export const listMyOrders = async (req, res) => res.json({ orders: (await all('orders')).filter((o) => o.userId === req.user._id).sort((a, b) => String(b.createdAt).localeCompare(String(a.createdAt))) });
export const getMyOrder = async (req, res) => { const order = await byId('orders', req.params.id); if (!order || order.userId !== req.user._id) throw new HttpError(404, 'Order not found.'); res.json({ order, statuses }); };

export const dashboard = async (req, res) => {
  const [books, users, orders] = await Promise.all([all('books'), all('users'), all('orders')]);
  const orderStatusCounts = Object.fromEntries(statuses.map((status) => [status, orders.filter((o) => o.status === status).length]));
  res.json({ stats: { totalBooks: books.length, totalUsers: users.filter((u) => u.role === 'customer').length, totalOrders: orders.length, grossSales: orders.reduce((sum, o) => sum + o.total, 0), orderStatusCounts }, recentOrders: orders.sort((a, b) => String(b.createdAt).localeCompare(String(a.createdAt))).slice(0, 8) });
};
export const adminBooks = async (req, res) => { req.query.limit = req.query.limit || '100'; return listBooks(req, res); };
export const adminCreateBook = async (req, res) => { const book = await insert('books', validateBook(req.body)); res.status(201).json({ book }); };
export const adminPatchBook = async (req, res) => { const current = await byId('books', req.params.id); if (!current) throw new HttpError(404, 'Book not found.'); const book = await update('books', current._id, { ...validateBook({ ...current, ...req.body }), updatedAt: new Date().toISOString() }); res.json({ book }); };
export const adminDeleteBook = async (req, res) => { if (!(await remove('books', req.params.id))) throw new HttpError(404, 'Book not found.'); res.json({ message: 'Book deleted.' }); };
export const adminCategories = async (req, res) => res.json({ categories: await all('categories') });
export const adminCreateCategory = async (req, res) => { const name = trim(req.body.name); if (name.length < 2) throw new HttpError(400, 'Category name must contain at least 2 characters.'); if (await findOne('categories', (c) => c.name.toLowerCase() === name.toLowerCase())) throw new HttpError(409, 'Category already exists.'); const category = await insert('categories', { name, slug: name.toLowerCase().replaceAll(' ', '-'), description: trim(req.body.description) }); res.status(201).json({ category }); };
export const adminDeleteCategory = async (req, res) => { const category = await byId('categories', req.params.id); if (!category) throw new HttpError(404, 'Category not found.'); if (await findOne('books', (b) => b.category === category.name)) throw new HttpError(409, 'Move or remove books in this category first.'); await remove('categories', category._id); res.json({ message: 'Category deleted.' }); };
export const adminUsers = async (req, res) => { const query = trim(req.query.q).toLowerCase(); const users = (await all('users')).filter((u) => !query || `${u.name} ${u.email}`.toLowerCase().includes(query)).map(cleanUser); res.json({ users }); };
export const adminOrders = async (req, res) => { let orders = await all('orders'); if (req.query.status) orders = orders.filter((o) => o.status === req.query.status); const q = trim(req.query.q).toLowerCase(); if (q) orders = orders.filter((o) => `${o.orderNumber} ${o.customerName} ${o.customerEmail}`.toLowerCase().includes(q)); orders.sort((a, b) => String(b.createdAt).localeCompare(String(a.createdAt))); res.json({ orders }); };
export const adminOrderStatus = async (req, res) => {
  const status = trim(req.body.status); if (!statuses.includes(status)) throw new HttpError(400, `Status must be one of: ${statuses.join(', ')}.`);
  const order = await byId('orders', req.params.id); if (!order) throw new HttpError(404, 'Order not found.');
  const updated = await update('orders', order._id, { status, statusHistory: [...(order.statusHistory || []), { status, at: new Date().toISOString(), note: trim(req.body.note) }] });
  res.json({ order: updated });
};
