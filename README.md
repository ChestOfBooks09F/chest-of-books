# ChestOfBooks

ChestOfBooks is a bookstore monorepo with a Flutter client, one Express REST API, and a React administrator dashboard. The mobile and web clients share the same locked palette: `#111318`, `#1B2028`, `#D89B45`, `#F5F0E8`, `#A7AFBC`, and `#303744`.

The referenced Word requirements document was not present in the workspace, so the supplied master prompt was used as the requirements source. This project is self-contained and does not depend on another team's repository.

## Project areas

- [Flutter client](mobile_app/README.md) — Material 3, secure token storage, catalog/cart/COD checkout/orders/profile.
- [Express API](backend/README.md) — JSON demo storage or MongoDB Atlas through Mongoose, JWT auth, role checks, centralized errors.
- [Admin dashboard](admin_dashboard/README.md) — React + Vite + TypeScript + Tailwind.
- [Documentation](documentation/USER_GUIDE.md) — user/developer/API/schema/testing/deployment guides.
- [Project audit](PROJECT_AUDIT.md), [requirements checklist](REQUIREMENTS_CHECKLIST.md), [database audit](DATABASE_AUDIT.md), [implementation plan](IMPLEMENTATION_PLAN.md), [final report](FINAL_REPORT.md).

## Start the local demo

1. Start the API: `cd backend`, `npm install`, `npm run dev`. Health: `http://localhost:4000/api/health`.
2. Start the dashboard: `cd admin_dashboard`, `npm install`, `npm run dev`. Dashboard: `http://localhost:5173/`.
3. Start the Flutter client: `cd mobile_app`, `flutter pub get`, then `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000/api` or `flutter run` for Android.

Demo reader: `demo@bookstore.local` / `DemoPass123!`  
Demo admin: `admin@bookstore.local` / `AdminPass123!`

Demo emails are intentionally preserved for compatibility with the existing demo JSON data. Demo accounts and sample records are seeded only in local JSON demo mode. `backend/data/demo-store.json` is preserved and must not be deleted or reset without explicit approval.

## Storage modes

`backend/.env` supports:

- `STORAGE_MODE=json` — local demo/dev provider backed by `backend/data/demo-store.json`.
- `STORAGE_MODE=mongodb` — MongoDB Atlas via Mongoose. Requires real `MONGODB_URI` and `JWT_SECRET`.
- `DEMO_MODE` remains as a backward-compatible alias for `STORAGE_MODE`.
- Production requires `STORAGE_MODE=mongodb`; the server fails explicitly rather than silently falling back to JSON.

No MongoDB URI, Atlas project, cluster, database user, or connection was supplied or invented. The active configured mode at the time of writing is JSON demo mode. See [DATABASE_AUDIT.md](DATABASE_AUDIT.md) before any migration.

## Verification summary

Baseline and post-change checks are recorded in [TESTING_REPORT.md](documentation/TESTING_REPORT.md). Backend tests, admin build/typecheck, Flutter analyze/test and Flutter web build were executed where the environment allowed. Android emulator startup is blocked on this machine by a missing hypervisor driver; MongoDB Atlas setup is blocked at the authenticated login step.

## Deployment

No deployment, hosting account, or published app is claimed. See [DEPLOYMENT_GUIDE.md](documentation/DEPLOYMENT_GUIDE.md). Do not deploy with demo data, demo credentials, or JSON storage.
