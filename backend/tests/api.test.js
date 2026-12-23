import test, { before, after } from 'node:test';
import assert from 'node:assert/strict';
import os from 'node:os';
import path from 'node:path';
import fs from 'node:fs/promises';

let app, server, base, tempDir, customerToken, adminToken, book, order;

before(async () => {
  tempDir = await fs.mkdtemp(path.join(os.tmpdir(), 'chestofbooks-api-'));
  process.env.NODE_ENV = 'test';
  process.env.STORAGE_MODE = 'json';
  process.env.DEMO_MODE = 'true';
  process.env.DATA_FILE = path.join(tempDir, 'demo-store.json');
  process.env.JWT_SECRET = 'test-only-secret';
  const storage = await import('../src/services/store.js');
  await storage.connectStore();
  ({ default: app } = await import('../src/server.js'));
  server = app.listen(0, '127.0.0.1');
  await new Promise((resolve) => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}/api`;
});

after(async () => {
  if (server) await new Promise((resolve) => server.close(resolve));
  if (tempDir) await fs.rm(tempDir, { recursive: true, force: true });
});

async function call(route, { method = 'GET', token, body } = {}) {
  const response = await fetch(`${base}${route}`, { method, headers: { ...(body ? { 'content-type': 'application/json' } : {}), ...(token ? { authorization: `Bearer ${token}` } : {}) }, body: body ? JSON.stringify(body) : undefined });
  return { status: response.status, data: await response.json() };
}

test('customer and administrator share the ChestOfBooks API contract', async (t) => {
  await t.test('health, registration, and validation', async () => {
    const health = await call('/health');
    assert.equal(health.data.status, 'ok');
    assert.equal(health.data.mode, 'demo-json');
    const invalid = await call('/auth/register', { method: 'POST', body: { name: 'A', email: 'not-an-email', password: 'short' } });
    assert.equal(invalid.status, 400);
    const created = await call('/auth/register', { method: 'POST', body: { name: 'QA Reader', email: 'qa.reader@example.test', password: 'ReaderPass123!' } });
    assert.equal(created.status, 201);
    customerToken = created.data.token;
    assert.equal(created.data.user.role, 'customer');
    assert.equal('passwordHash' in created.data.user, false);
    const badLogin = await call('/auth/login', { method: 'POST', body: { email: 'qa.reader@example.test', password: 'wrong-password' } });
    assert.equal(badLogin.status, 401);
  });

  await t.test('catalog, review, wishlist, and stock validation', async () => {
    const catalog = await call('/books?sort=price_asc');
    assert.ok(catalog.data.books.length >= 12);
    const categories = await call('/categories');
    assert.ok(categories.data.categories.length >= 6);
    book = catalog.data.books.find((item) => item.stock > 0);
    assert.ok(book);
    const categoryResult = await call(`/books?category=${encodeURIComponent(book.category)}`);
    assert.ok(categoryResult.data.books.every((item) => item.category === book.category));
    const searched = await call(`/books?q=${encodeURIComponent(book.author)}`);
    assert.ok(searched.data.books.some((item) => item._id === book._id));
    const noStock = catalog.data.books.find((item) => item.stock === 0);
    const invalidQty = await call('/cart/items', { method: 'POST', token: customerToken, body: { bookId: book._id, quantity: 0 } });
    assert.equal(invalidQty.status, 400);
    const unavailable = await call('/cart/items', { method: 'POST', token: customerToken, body: { bookId: noStock._id, quantity: 1 } });
    assert.equal(unavailable.status, 409);
    const saved = await call(`/wishlist/${book._id}`, { method: 'POST', token: customerToken });
    assert.equal(saved.status, 201);
    const review = await call(`/books/${book._id}/reviews`, { method: 'POST', token: customerToken, body: { rating: 5, body: 'A clear and enjoyable read.' } });
    assert.equal(review.status, 201);
    const duplicateReview = await call(`/books/${book._id}/reviews`, { method: 'POST', token: customerToken, body: { rating: 4, body: 'A second review attempt.' } });
    assert.equal(duplicateReview.status, 409);
    const liked = await call(`/reviews/${review.data.review._id}/like`, { method: 'POST', token: customerToken });
    assert.equal(liked.data.liked, true);
  });

  await t.test('cart checkout validates COD and makes an owned order', async () => {
    const added = await call('/cart/items', { method: 'POST', token: customerToken, body: { bookId: book._id, quantity: 2 } });
    assert.equal(added.data.items[0].quantity, 2);
    assert.equal(added.data.total, book.price * 2);
    const itemId = added.data.items[0].itemId;
    const increased = await call(`/cart/items/${itemId}`, { method: 'PATCH', token: customerToken, body: { quantity: 3 } });
    assert.equal(increased.data.total, book.price * 3);
    await call(`/cart/items/${itemId}`, { method: 'PATCH', token: customerToken, body: { quantity: 2 } });
    const address = await call('/users/addresses', { method: 'POST', token: customerToken, body: { recipient: 'QA Reader', phone: '+923001234567', line1: '12 Reading Lane', city: 'Lahore', region: 'Punjab', postalCode: '54000', country: 'Pakistan' } });
    const addressId = address.data.addresses[0]._id;
    const rejectedPayment = await call('/orders', { method: 'POST', token: customerToken, body: { addressId, paymentMethod: 'Card' } });
    assert.equal(rejectedPayment.status, 400);
    const idempotencyKey = 'qa-checkout-20261216';
    const placed = await call('/orders', { method: 'POST', token: customerToken, body: { addressId, paymentMethod: 'Cash on Delivery', total: 1, idempotencyKey } });
    assert.equal(placed.status, 201);
    order = placed.data.order;
    assert.equal(order.total, book.price * 2);
    assert.equal(order.status, 'Pending');
    assert.equal(order.paymentMethod, 'Cash on Delivery');
    assert.equal(order.idempotencyKey, idempotencyKey);
    const replay = await call('/orders', { method: 'POST', token: customerToken, body: { addressId, paymentMethod: 'Cash on Delivery', idempotencyKey } });
    assert.equal(replay.status, 200);
    assert.equal(replay.data.order._id, order._id);
    assert.equal((await call('/orders/my', { token: customerToken })).data.orders.length, 1);
    assert.equal((await call('/cart', { token: customerToken })).data.items.length, 0);
    assert.equal((await call(`/orders/${order._id}`, { token: customerToken })).data.order._id, order._id);
    const forbidden = await call('/admin/dashboard', { token: customerToken });
    assert.equal(forbidden.status, 403);
    const stolen = await call(`/orders/${order._id}`, { token: (await call('/auth/login', { method: 'POST', body: { email: 'demo@bookstore.local', password: 'DemoPass123!' } })).data.token });
    assert.equal(stolen.status, 404);
  });

  await t.test('admin updates status visible to the customer', async () => {
    const login = await call('/auth/login', { method: 'POST', body: { email: 'admin@bookstore.local', password: 'AdminPass123!' } });
    adminToken = login.data.token;
    const createdBook = await call('/admin/books', { method: 'POST', token: adminToken, body: { title: 'QA Catalog Check', author: 'Test Author', category: 'Testing', price: 999, stock: 3 } });
    assert.equal(createdBook.status, 201);
    const editedBook = await call(`/admin/books/${createdBook.data.book._id}`, { method: 'PATCH', token: adminToken, body: { ...createdBook.data.book, price: 1099 } });
    assert.equal(editedBook.data.book.price, 1099);
    const removedBook = await call(`/admin/books/${createdBook.data.book._id}`, { method: 'DELETE', token: adminToken });
    assert.equal(removedBook.status, 200);
    const createdCategory = await call('/admin/categories', { method: 'POST', token: adminToken, body: { name: 'QA Collection' } });
    assert.equal(createdCategory.status, 201);
    assert.equal((await call(`/admin/categories/${createdCategory.data.category._id}`, { method: 'DELETE', token: adminToken })).status, 200);
    const update = await call(`/admin/orders/${order._id}/status`, { method: 'PATCH', token: adminToken, body: { status: 'Shipped' } });
    assert.equal(update.data.order.status, 'Shipped');
    const customerView = await call(`/orders/${order._id}`, { token: customerToken });
    assert.equal(customerView.data.order.status, 'Shipped');
    assert.equal(customerView.data.order.statusHistory.at(-1).status, 'Shipped');
  });
});
