# EcoCollect: Phase 2 in-house web service

A Laravel 13 + MySQL REST API for the EcoCollect Smart Community Recycling & Collection Management System (ITT632).

Phase 2 builds the backend only. It does **not** use Firebase, Google Maps or AWS. The Phase 1 Flutter app (`lib/`) and admin prototype (`admin_web/`) were not modified.

```
EcoCollect/
├── lib/ …                      Phase 1 Flutter app (unchanged)
├── admin_web/                  Phase 1 admin prototype (unchanged)
├── backend/                    ← Phase 2 Laravel API
│   ├── app/Auth/               dev token + Firebase verifier stub
│   ├── app/Enums/              statuses, roles, types
│   ├── app/Http/Controllers/Api/
│   ├── app/Http/Middleware/    api.auth, role
│   ├── app/Http/Requests/      validation
│   ├── app/Http/Resources/     JSON shapes
│   ├── app/Models/             13 Eloquent models (+ status history)
│   ├── app/Policies/           ownership rules
│   ├── app/Services/           PickupService, RewardService, NotificationService
│   ├── database/migrations/    schema
│   ├── database/seeders/       demo data
│   ├── tests/Feature/Api/      51 feature tests
│   ├── postman/                Postman collection + last run result
│   └── docs/API_REFERENCE.md   every endpoint
└── docs/
    ├── FLUTTER_INTEGRATION_PLAN.md
    └── ADMIN_DASHBOARD_INTEGRATION.md
```

---

## 1. Requirements

| Tool | Version used | Where (Laragon) |
|---|---|---|
| PHP | 8.3.30 (needs `pdo_mysql`, `mbstring`, `openssl`; `zip` only for Composer) | `C:\laragon\bin\php\php-8.3.30-Win32-vs16-x64` |
| MySQL | 8.4.3 | `C:\laragon\bin\mysql\mysql-8.4.3-winx64` |
| Composer | 2.x | `C:\laragon\bin\composer\composer.phar` |
| Node.js (optional, for Newman) | 24.x | |

PHP and Composer are **not on PATH** on this machine. Either open the *Laragon Terminal* (which adds them), or prefix commands as shown below.

## 2. First-time setup (Laragon)

1. **Start Laragon**, then click *Start All*. Only MySQL is needed; Apache/Nginx are not used because we use `artisan serve`.
2. **Create the databases.** In *Database* → HeidiSQL, or from a terminal:
   ```powershell
   C:\laragon\bin\mysql\mysql-8.4.3-winx64\bin\mysql.exe -uroot -e "CREATE DATABASE IF NOT EXISTS ecocollect_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; CREATE DATABASE IF NOT EXISTS ecocollect_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
   ```
3. **Install dependencies and configure** (PowerShell):
   ```powershell
   cd C:\laragon\www\EcoCollect\backend
   $env:PATH = "C:\laragon\bin\php\php-8.3.30-Win32-vs16-x64;$env:PATH"
   php -d extension=zip C:\laragon\bin\composer\composer.phar install
   copy .env.example .env        # skip if .env already exists
   php artisan key:generate
   ```
   In `.env`, set `ECO_DEV_AUTH=true` for local testing. The DB settings in `.env.example` already point at `ecocollect_db` with `root` and an empty password.
4. **Create tables and demo data:**
   ```powershell
   php artisan migrate:fresh --seed
   ```

> **Composer note.** If Composer fails with *"The zip extension and unzip/7z commands are both missing"* followed by a git *"dubious ownership"* error, pass `-d extension=zip` as shown. Laragon's PHP has `php_zip.dll`, but `php.ini` does not enable it.

## 3. Running the API

```powershell
cd C:\laragon\www\EcoCollect\backend
$env:PATH = "C:\laragon\bin\php\php-8.3.30-Win32-vs16-x64;$env:PATH"
php artisan serve --host=127.0.0.1 --port=8000
```

Open `http://127.0.0.1:8000/api`. You should get `{"success":true,"message":"EcoCollect API","data":{…,"dev_auth":true}}`.

To test from a physical phone on the same Wi-Fi, use `--host=0.0.0.0` and add a Windows Firewall rule for port 8000.

## 4. Demo accounts (all fictitious)

| Role | E-mail | Name |
|---|---|---|
| Admin | `admin@ecocollect.my` | Nadia Azman |
| Operator | `operator@ecocollect.my` | Aiman Hakim |
| Operator | `operator2@ecocollect.my` · `operator3@…` | Farid Iskandar · Siti Mariam |
| Member | `member@ecocollect.my` | Melissa Hana (738 pts after seeding) |
| Member | `member2@…` … `member5@ecocollect.my` | Daniel Lim, Priya Raman, Haziq Rahman, Aisyah Zainal |

The seeded data contains:

* 6 categories, using the same rates as the app: Plastic 20, Paper 15, Glass 10, Metal 30, Electronics 50 and Cardboard 12 points/kg.
* 6 centres. These are marked `[Demo]` and are **not** official facility listings.
* 9 rewards, one of them out of stock.
* 13 pickups `EC-00001…EC-00013`, covering every status: pending, approved, assigned, collected, completed, rejected (by admin and at verification) and cancelled. Member addresses use "Jalan Demo / Contoh / Sampel / Ujian … (demo address)".
* The matching assignments, collection records, status timelines, point transactions, one redemption, a `[Demo]` starting-balance adjustment, and notifications.

Pickups are seeded **through the real services**, so the demo data obeys the same rules as API traffic.

## 5. Authentication in Phase 2 (read this)

```http
POST /api/dev/login
{ "email": "member@ecocollect.my" }
→ data.token  →  send as  Authorization: Bearer <token>
```

**This login has limitations:**

* **No password.** Anyone who can reach `/api/dev/login` can act as any user. It exists only so that the API can be tested before Firebase arrives.
* **Double-gated.** It works only when `ECO_DEV_AUTH=true` **and** `APP_ENV` is `local` or `testing`.
  * In any other environment the route is **not registered**, and existing dev tokens are rejected, even if `ECO_DEV_AUTH=true` was copied by mistake. The app also logs a `critical` warning in that case. The `.env.example` default is `false`.
  * Verified: `APP_ENV=production` with `ECO_DEV_AUTH=true` gives "no routes matching api/dev" (see the test results below).
* **Tokens.** They look like `dev.<userId>.<expiry>.<HMAC-SHA256 signed with APP_KEY>`. They cannot be forged without `APP_KEY`, they expire after 24 h, and they are not stored server-side, so there is no logout or revoke.
* **Phase 3** replaces this with Firebase ID tokens:
  1. Implement `App\Auth\FirebaseTokenVerifier`. The steps are in its docblock.
  2. Set `ECO_AUTH_DRIVER=firebase` and `ECO_DEV_AUTH=false`.
  3. Users are matched on `users.firebase_uid`. `password` is nullable and unused.
  4. Controllers, policies and services do not change. They only see `Auth::user()`.

Suspended users get `403` on every authenticated endpoint.

## 6. Access control

| Rule | Where enforced |
|---|---|
| Only members submit pickups | `PickupRequestPolicy::create` |
| Only the assigned operator records a collection, or rejects as "unable to collect" | `PickupRequestPolicy::collect/changeStatus` (+ `role:operator`) |
| Only admins approve, assign and verify | `role:admin` middleware + policy |
| Members see and change only their own requests | `PickupRequestPolicy::view/update/delete`; list queries are scoped by role |
| Operators see only their own assignments and collections | `PickupRequestController::scopeFor`, `OperatorController::ensureCanSee`, `CollectionController` |
| Users read only their own rewards, notifications and profile | `UserPolicy`, scoped notification queries (other users' items → 404) |
| Mass assignment | `role`, `status`, `user_id`, `request_code`, pickup `status`, `actual_weight`, and all ledger/redemption columns are not fillable. They are set only by services or explicit admin code |

The full status machine and the endpoint-by-endpoint permissions are in [backend/docs/API_REFERENCE.md](backend/docs/API_REFERENCE.md).

## 7. Database

The schema has 13 required tables, plus `pickup_status_histories` (drives the tracking timeline) and the Laravel system tables. All foreign keys and indexes are listed below.

* `users`: `firebase_uid` unique nullable, `password` nullable, `role` enum, `status` enum.
* `recycling_centres` ⟷ `categories` via `centre_categories`, unique pair, cascade.
* `pickup_requests`:
  * `user_id`, restrict on delete.
  * Unique `request_code` `EC-#####`.
  * Indexes `(user_id,status)` and `(status,preferred_date)`.
  * Owns `pickup_items` (unique per category), `pickup_images` (URL only), `pickup_assignments` (one per pickup) and `collection_records` (one per pickup).
* `reward_transactions`: signed `points`. **Unique `(pickup_request_id, transaction_type)`** prevents double awards at the DB level.
* `reward_redemptions`: unique `voucher_code`.
* `notifications`: optional `pickup_request_id`, used for deep links.

Extra columns beyond the brief:

* `categories.co2_saved_per_kg` (impact card)
* `rewards.reward_type`, `partner` (app filters)
* `pickup_requests.status_reason`
* `notifications.pickup_request_id`
* `reward_transactions.reward_redemption_id`

## 8. Testing

### 8.1 Laravel feature tests (51 tests, 295 assertions)

```powershell
cd C:\laragon\www\EcoCollect\backend
php artisan test                       # in-memory SQLite (fast)
```

To run the same suite against real MySQL (`ecocollect_test`), which exercises the enums, row locks and unique indexes:

```powershell
$env:DB_CONNECTION="mysql"; $env:DB_DATABASE="ecocollect_test"
php vendor\bin\phpunit
Remove-Item Env:DB_CONNECTION, Env:DB_DATABASE
```

Coverage of the required scenarios:

| # | Scenario | Test |
|---|---|---|
| 1 | Create and retrieve users | `UserApiTest::test_admin_can_create_and_retrieve_users` |
| 2 | Retrieve recycling centres | `CatalogueApiTest::test_centres_*` |
| 3 | Retrieve categories | `CatalogueApiTest::test_categories_are_public` |
| 4 | Submit a pickup request | `PickupWorkflowTest::test_member_can_submit_a_pickup_request` |
| 5 | Retrieve pickup history | `PickupWorkflowTest::test_member_sees_only_own_pickup_history` |
| 6 | Assign an operator | `…::test_full_workflow_assign_collect_verify_awards_points` |
| 7 | Update collection status | same, plus `test_only_the_assigned_operator_can_update_progress` |
| 8 | Submit collection verification | same (operator's collection record and evidence) |
| 9 | Approve collection verification | same |
| 10 | Award reward points | same (3.5 kg × 20 + 2 kg × 15 = 100) |
| 11 | Retrieve reward balance | same, plus `RewardApiTest::test_member_can_redeem_with_enough_points` |
| 12 | Redeem rewards | `RewardApiTest::test_member_can_redeem_with_enough_points` |
| 13 | Reject when points are insufficient | `RewardApiTest::test_redemption_rejected_when_points_insufficient` |
| 14 | Prevent duplicate reward transactions | `PickupWorkflowTest::test_points_are_never_awarded_twice` |
| 15 | Prevent unauthorised access | `AuthAndAccessTest` (no, forged, expired or production token; suspended; wrong role) |
| 16 | Prevent access to other users' records | `UserApiTest`, `PickupWorkflowTest`, `RewardApiTest`, `NotificationApiTest` |

Additional tests cover:

* Validation (422 with field errors).
* Mass-assignment attempts.
* The 2 kg minimum.
* Cancelled and rejected requests earning no points.
* Statuses that cannot be set directly.
* Edits being allowed only while pending.
* Out-of-stock and inactive rewards.
* CRUD for centres, categories and rewards.
* Catalogue filters and distance sorting.
* Delete protection for records with history.
* Notifications.

### 8.2 Postman (live HTTP against MySQL)

Import `backend/postman/EcoCollect_Phase2.postman_collection.json` into Postman. It contains 51 requests in 8 folders, and they must run in order because tokens and ids are passed between requests. To run it:

1. `php artisan migrate:fresh --seed`
2. `php artisan serve`
3. Either use *Run collection* in Postman, or from the command line:

```powershell
npx newman@6.2.3 run postman\EcoCollect_Phase2.postman_collection.json
```

Last run result (2026-12-07): **51/51 requests, 127/127 assertions passed**. The full report is in `postman/results/newman-run.json`.

### 8.3 Other checks performed

* CORS preflight: `http://localhost:8766` (admin) and any `http://localhost:<port>` (Flutter web, local only) are allowed. `https://evil.example` gets no `Access-Control-Allow-Origin`.
* `php artisan route:list` with `APP_ENV=production ECO_DEV_AUTH=true` shows no `/api/dev/login` route.

## 9. Connecting the clients

* **Flutter:** see [docs/FLUTTER_INTEGRATION_PLAN.md](docs/FLUTTER_INTEGRATION_PLAN.md). It covers the base URL via `--dart-define`, the central HTTP client, `ApiException`, the token header, model mapping (including adding the `cancelled` and `adjustment` enum values), loading and error states, and the order of work. The screens were not changed in Phase 2.
* **Admin dashboard:** see [docs/ADMIN_DASHBOARD_INTEGRATION.md](docs/ADMIN_DASHBOARD_INTEGRATION.md). It covers Stage A (the static prototype calling the API) and Stage B (migration to Blade using the same services). `admin_web/` was not changed.

## 10. Known limitations and Phase 3 hand-off

| Item | Status |
|---|---|
| Real authentication | Dev login only (local). Firebase verifier stub ready: `app/Auth/FirebaseTokenVerifier.php` |
| Image upload | Not implemented. The API accepts `http(s)://` or `s3://` references only. Phase 3: pre-signed S3 upload endpoint |
| Push notifications | Stored in MySQL only. Phase 3: send through FCM from `NotificationService::notify()` |
| Maps / geocoding | Centres use stored lat/lng, and distance is computed server-side (Haversine). No Google API calls |
| Timezone | `config/app.php` uses UTC. Timestamps are ISO-8601 with offset; the app should convert to local time |
| `php artisan serve` speed | About 0.4 s per request on Windows (single-threaded dev server). Use Laragon's Nginx/Apache or a real host for anything beyond local testing |
| Admin weight correction at verification | Not supported. The admin approves or rejects the operator's weights. To fix a wrong weight, reject it and resubmit the pickup |
| Redemption cancellation / voucher "used" | Status column exists (`issued/used/cancelled`), but there are no endpoints yet |
