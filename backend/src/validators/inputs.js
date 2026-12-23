import { HttpError } from '../utils/errors.js';

const trim = (value) => typeof value === 'string' ? value.trim() : '';

export function validateBook(body) {
  const title = trim(body.title), author = trim(body.author), category = trim(body.category);
  const price = Number(body.price), stock = Number(body.stock);
  if (!title || !author || !category) throw new HttpError(400, 'Title, author, and category are required.');
  if (!Number.isFinite(price) || price < 0 || !Number.isInteger(stock) || stock < 0) throw new HttpError(400, 'Enter a valid non-negative price and whole-number stock.');
  const publisher = trim(body.publisher), isbn = trim(body.isbn);
  if (publisher.length > 120 || isbn.length > 40) throw new HttpError(400, 'Publisher or ISBN is too long.');
  return { title, author, category, publisher, isbn, price: Math.round(price), stock, description: trim(body.description), coverUrl: trim(body.coverUrl), releaseDate: trim(body.releaseDate) || new Date().toISOString().slice(0, 10), rating: Math.max(0, Math.min(5, Number(body.rating) || 0)), popularity: Math.max(0, Number(body.popularity) || 0), featured: Boolean(body.featured) };
}

export function validateAddress(body) {
  const recipient = trim(body.recipient), phone = trim(body.phone), line1 = trim(body.line1), city = trim(body.city), postalCode = trim(body.postalCode);
  if (!recipient || !phone || !line1 || !city || !postalCode) throw new HttpError(400, 'Recipient, phone, street address, city, and postal code are required.');
  return { recipient, phone, line1, line2: trim(body.line2), city, region: trim(body.region), postalCode, country: trim(body.country) || 'Pakistan', isDefault: Boolean(body.isDefault) };
}

export function validateQuantity(value) {
  const quantity = Number(value);
  if (!Number.isInteger(quantity) || quantity < 1 || quantity > 20) throw new HttpError(400, 'Quantity must be a whole number from 1 to 20.');
  return quantity;
}
