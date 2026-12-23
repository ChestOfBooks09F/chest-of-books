# ChestOfBooks Admin Dashboard

React, Vite, TypeScript, and Tailwind dashboard using the shared Express API and the ChestOfBooks palette.

## Run

Use Node.js 20+: run `npm install`, then `npm run dev`. Copy `.env.example` to `.env.local` to change `VITE_API_BASE_URL` (default `http://localhost:4000/api`). Checks/build: `npm run check` and `npm run build`; preview with `npm run preview`.

In local JSON demo mode, sign in with `admin@bookstore.local` / `AdminPass123!`. The server verifies the stored admin role on every `/api/admin/*` request; the dashboard does not decide authorization by itself.

## Current screens

- Overview: totals, revenue, sales chart, order statuses, recent orders, bestsellers, low-stock panel.
- Books: search/filter/pagination, add/edit/delete, cover URL, price, stock and featured flag.
- Categories: list/create/delete.
- Orders: search/status filter and status changes.
- Customers: search/read-only directory.

The dashboard uses the same backend and database selected by the API. Dedicated author/publisher management, a full order-detail screen, and a separate inventory-adjustment workflow are not implemented; authors are derived from books, publisher is not modeled, inventory is the book `stock` field, and order snapshots are visible in the orders table.

See the [API contract](../documentation/API_DOCUMENTATION.md) and [deployment guide](../documentation/DEPLOYMENT_GUIDE.md).
