# ChestOfBooks API

Express REST API for the Flutter client and React admin dashboard. One service layer selects either local JSON demo storage or MongoDB Atlas via Mongoose.

## Run locally

1. Install Node.js 20 or later.
2. In this folder, run `npm install`.
3. Copy `.env.example` to `.env` and set values for the environment you need.
4. Run `npm run dev` and open `http://localhost:4000/api/health`.

Health reports `{ status, mode, storageMode, mongoConnected, time }`. `mode` is `demo-json` for JSON demo storage and `mongodb` for Atlas/Mongoose.

## Storage modes

Set `STORAGE_MODE` explicitly:

```env
# Local development / demo
STORAGE_MODE=json
DEMO_MODE=true
DATA_FILE=./data/demo-store.json
RESET_DEMO_DATA=false

# Production / Atlas (credentials supplied by operator only)
STORAGE_MODE=mongodb
NODE_ENV=production
MONGODB_URI=<operator-supplied Atlas Node.js connection string>
JWT_SECRET=<operator-supplied long random value>
CLIENT_ORIGINS=https://admin.example.com
```

Rules:

- `DEMO_MODE` remains as a backward-compatible alias when `STORAGE_MODE` is unset.
- `NODE_ENV=production` requires `STORAGE_MODE=mongodb`; JSON demo storage is refused in production.
- Mongo mode requires both `MONGODB_URI` and `JWT_SECRET` and fails at startup if either is missing. There is no silent fallback to JSON.
- Demo mode uses an ephemeral JWT secret when none is configured, so no usable secret is stored in source.
- `backend/data/demo-store.json` is preserved. It is not deleted, reseeded, or migrated by this project. `RESET_DEMO_DATA=false` is the safe setting.

Demo accounts exist only in JSON demo data: `demo@bookstore.local` / `DemoPass123!` and `admin@bookstore.local` / `AdminPass123!`. Keep those email addresses unchanged for compatibility. Set SMTP variables to enable emailed password-reset tokens; demo mode may otherwise return a local reset token.

## MongoDB Atlas

Atlas must be the primary production database. The Mongoose models are in `src/models/index.js` and cover users, books, categories, carts, wishlists, orders, and reviews. Empty collections are seeded with catalog-only data; demo users are never inserted into Atlas. Authors are derived from `books.author`, addresses are embedded in users, and inventory is `books.stock`.

Checkout stock/order operations are serialized inside one backend process with `withStoreWrite`. MongoDB transactions are not enabled, so a replica-set transaction or equivalent reservation strategy is still required before multi-instance high-volume deployment. Do not import demo data into a production database without a reviewed migration and explicit approval.

## API

All routes are under `/api`. Authenticated routes use `Authorization: Bearer <token>`. Admin routes additionally check the stored server-side role. Prices, totals, and stock are read from the backend catalog during checkout; submitted client totals are ignored. Payment is COD only.

See the [API contract](../documentation/API_DOCUMENTATION.md) and [database audit](../DATABASE_AUDIT.md).
