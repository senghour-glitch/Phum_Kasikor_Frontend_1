# Phum Kasikor API Route Audit and Integration Report

Date: 2026-12-04

## Problems discovered

- `ApiClient` built a base URL ending in `/api` without a trailing slash, then sent relative paths such as `auth/login`. URI resolution can treat `api` as the final path segment and drop it. The base URL now ends with `/api/`.
- Farmer profile loading requested `GET /api/me`, which Laravel does not register. The client now calls `GET /api/auth/me`.
- The requested customer profile paths (`/api/customer/profile`) do not exist in this backend. The existing authenticated shared profile routes are `/api/profile` (`GET` and `PUT`), and Flutter already uses these.
- The requested flat farmer product paths (`/api/farmer/products`) do not exist. Existing CRUD is farm scoped at `/api/farmer/farms/{farm}/products`; the Flutter farmer product controller uses that feature-backed route family. No duplicate or unsupported routes were added.
- Laravel Pint reports pre-existing style violations across controllers, models, migrations, and seeders, and reports a PHP parse error in `app/Models/UserSession.php` at line 26 (`publice`). No backend source files were changed.

## Root causes

- Dio resolves relative paths against the configured base URI, so the API base URI must retain a trailing slash.
- The farmer profile client used a shorthand path that did not match Laravel's registered authenticated-user URI.
- The desired endpoint inventory differs from the established Laravel and Flutter feature contracts for profile and farmer product operations.

## Files modified

- Flutter: `lib/core/network/api_client.dart` — preserve a trailing slash on the normalized `/api/` base URL.
- Flutter: `lib/controller/farmer/profile_controller.dart` — use `auth/me`.
- Laravel: none. The backend project is outside the writable workspace for this session.

## Endpoints verified

`php artisan route:list --path=api` completed and showed 93 routes. The intended API prefix is registered exactly once: there is no `/apiauth`, `/apicustomer`, `/api/api`, or `/api/v1` route prefix.

- `POST /api/auth/register`, `POST /api/auth/login`, `POST /api/auth/logout`, `GET /api/auth/me`
- `GET /api/customer/products`, `GET /api/customer/categories`, `GET /api/customer/products/{product}`
- `GET /api/profile`, `PUT /api/profile`
- `GET /api/farmer/farms`, `POST /api/farmer/farms`
- `GET|POST /api/farmer/farms/{farm}/products`, `GET|PUT|DELETE /api/farmer/farms/{farm}/products/{product}`

The `api` middleware applies to API routes. Auth routes and farmer/customer feature routes are protected by `auth:sanctum`; public location routes are not. The route table confirmed the actions and methods above.

## HTTP methods and tested statuses

The existing feature tests observed:

- Registration: `201 Created`, JSON includes user and token.
- `/api/auth/me`: `200 OK` with the authenticated user.
- Customer products, categories, and farmer farms: `200 OK` with a valid Sanctum bearer token.
- Login: `200 OK` with a token.
- Logout: `200 OK`; the current token is revoked.
- Empty registration payload: `422 Unprocessable Entity` with validation errors.
- `GET /api/auth/register`: `405 Method Not Allowed`.

These are Laravel feature-test responses, not requests to a running `127.0.0.1:8000` server. Product detail, profile updates, farmer CRUD, and device networking were not exercised over live HTTP.

## PostgreSQL and Sanctum results

- Laravel config reports `database.default = pgsql`; `.env.example` configures PostgreSQL on port 5432.
- PHPUnit config switches feature tests to in-memory SQLite. The passing tests therefore verify schema inserts and Sanctum token storage under SQLite, not a live PostgreSQL connection or the deployed PostgreSQL schema.
- Sanctum registration, bearer authentication, authenticated user retrieval, login token creation, logout, and token revocation passed in the feature suite.
- No migrations were run and no database was reset.

## Flutter results

- `flutter analyze` was invoked but did not return output within two minutes. It was stopped; analysis status is therefore unverified.
- No Flutter tests were run.
- `ApiClient` logs only method, path, and status and omits request/response bodies and headers. Token storage uses Flutter Secure Storage.

## Checks run

- `php artisan optimize:clear` — passed.
- `php artisan route:list --path=api` — passed; 93 routes listed.
- `php artisan test` — first run had 3 environment permission failures because PHPUnit could not write its cache and Laravel could not append to the backend log.
- `LOG_CHANNEL=stderr`, PHPUnit cache redirected to the temp directory, `php artisan test --do-not-cache-result` — passed: 11 tests, 46 assertions.
- `./vendor/bin/pint --test` — failed on existing backend formatting findings and the parse error in `UserSession.php`.

## Remaining issues

- Backend edits are unavailable from this workspace because the Laravel project is outside the writable root. The Pint parse error and existing formatting failures remain.
- The requested `/api/customer/profile` and flat `/api/farmer/products` routes are absent; actual profile routes are shared and farmer products are farm-scoped. Existing Flutter usage matches the existing backend contracts.
- PostgreSQL connectivity/schema and live server HTTP behavior remain unverified.
- Flutter analyzer completion remains unverified.
