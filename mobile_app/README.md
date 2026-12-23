# ChestOfBooks Flutter client

Flutter + Dart Material 3 client for the shared Express API. The visual palette is centralized in `lib/theme.dart`. The Dart package is `chestofbooks`; the Android application id is `com.chestofbooks.app` and the launcher label is `ChestOfBooks`.

## Run

Install Flutter and an Android SDK, start the backend at port 4000, then run `flutter pub get`.

- Android emulator: default API is `http://10.0.2.2:4000/api`.
- Physical Android device: `--dart-define=API_BASE_URL=http://<computer-lan-address>:4000/api`.
- Chrome/web on this machine: `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000/api`.

`android/local.properties` points to `C:\Users\Aptech\AppData\Local\Android\Sdk` on the development machine. The manifest permits cleartext traffic for local development; use HTTPS and disable cleartext traffic in production.

Tokens are stored with `flutter_secure_storage` under `chestofbooks_session_token`. Book cover art is fetched from URLs returned by the API; a fallback appears if a cover is unavailable.

## Implemented flows

Splash/session check, login/registration/logout, forgot/reset password UI, home/catalog/category browsing, search/category/author/sort filters, book details/reviews, wishlist, cart quantity management, COD checkout/confirmation, order history/status, profile/edit profile, address book, and FAQ/about. Loading/error/empty states are present across network-driven screens.

Automated coverage is intentionally narrow: theme and a shared section-heading widget test. Android emulator startup is blocked on this machine by missing virtualization support; Chrome was used for visual/runtime verification.

## Demo account

Reader: `demo@bookstore.local` / `DemoPass123!`  
Administrator (dashboard only): `admin@bookstore.local` / `AdminPass123!`

These accounts exist only in backend JSON demo data. Do not use demo credentials outside the local demo.
