import { Router } from 'express';
import rateLimit from 'express-rate-limit';
import * as api from '../controllers/api.js';
import { authenticate, requireAdmin } from '../middleware/auth.js';
import { asyncHandler } from '../utils/errors.js';
import { storageInfo } from '../../services/store.js';

export const router = Router();
const use = (handler) => asyncHandler(handler);
const authLimit = rateLimit({ windowMs: 15 * 60 * 1000, limit: 30, standardHeaders: 'draft-7', legacyHeaders: false, message: { message: 'Too many sign-in attempts. Try again in a few minutes.' } });

router.get('/health', use(async (req, res) => res.json({ status: 'ok', service: 'chestofbooks-api', ...storageInfo(), time: new Date().toISOString() })));
router.post('/auth/register', authLimit, use(api.register));
router.post('/auth/login', authLimit, use(api.login));
router.post('/auth/logout', authenticate, use(api.logout));
router.get('/auth/me', authenticate, use(api.me));
router.post('/auth/forgot-password', authLimit, use(api.forgotPassword));
router.post('/auth/reset-password', authLimit, use(api.resetPassword));

router.get('/books', use(api.listBooks));
router.get('/books/:id', use(api.getBook));
router.get('/categories', use(api.listCategories));
router.get('/authors', use(api.listAuthors));
router.get('/books/:id/reviews', use(api.getReviews));
router.post('/books/:id/reviews', authenticate, use(api.addReview));
router.post('/reviews/:id/like', authenticate, use(api.toggleReviewLike));

router.get('/users/profile', authenticate, use(api.getProfile));
router.patch('/users/profile', authenticate, use(api.patchProfile));
router.get('/users/addresses', authenticate, use(api.listAddresses));
router.post('/users/addresses', authenticate, use(api.addAddress));
router.patch('/users/addresses/:id', authenticate, use(api.patchAddress));
router.delete('/users/addresses/:id', authenticate, use(api.deleteAddress));

router.get('/cart', authenticate, use(api.getCart));
router.post('/cart/items', authenticate, use(api.addCartItem));
router.patch('/cart/items/:itemId', authenticate, use(api.patchCartItem));
router.delete('/cart/items/:itemId', authenticate, use(api.deleteCartItem));
router.get('/wishlist', authenticate, use(api.getWishlist));
router.post('/wishlist/:bookId', authenticate, use(api.addWishlist));
router.delete('/wishlist/:bookId', authenticate, use(api.deleteWishlist));
router.post('/orders', authenticate, use(api.createOrder));
router.get('/orders/my', authenticate, use(api.listMyOrders));
router.get('/orders/:id', authenticate, use(api.getMyOrder));

router.use('/admin', authenticate, requireAdmin);
router.get('/admin/dashboard', use(api.dashboard));
router.get('/admin/books', use(api.adminBooks));
router.post('/admin/books', use(api.adminCreateBook));
router.patch('/admin/books/:id', use(api.adminPatchBook));
router.delete('/admin/books/:id', use(api.adminDeleteBook));
router.get('/admin/categories', use(api.adminCategories));
router.post('/admin/categories', use(api.adminCreateCategory));
router.delete('/admin/categories/:id', use(api.adminDeleteCategory));
router.get('/admin/users', use(api.adminUsers));
router.get('/admin/orders', use(api.adminOrders));
router.patch('/admin/orders/:id/status', use(api.adminOrderStatus));
