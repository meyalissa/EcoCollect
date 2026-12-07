# EcoCollect API reference (Phase 2)

Base URL (local): `http://127.0.0.1:8000/api` (Android emulator: `http://10.0.2.2:8000/api`)

## Conventions

**Envelope.** Every response, success or error:

```json
{ "success": true, "message": "OK", "data": { } }
```

Validation errors add `errors`:

```json
{ "success": false, "message": "The name field is required. (and 1 more error)", "data": null,
  "errors": { "name": ["The name field is required."], "email": ["..."] } }
```

**Lists.** Lists marked *paginated* return `data: { items: [...], meta: { current_page, per_page, total, last_page } }`. Use `?page=` and `?per_page=` (max 100). Small catalogues (centres, categories, rewards) return a plain array.

**Auth.** Send `Authorization: Bearer <token>` and `Accept: application/json`. In Phase 2 the token comes from `POST /api/dev/login` (local only). In Phase 3 it will be a Firebase ID token, and no endpoint changes.

**Status codes.**

| Code | Meaning |
|---|---|
| 200 / 201 | OK / created |
| 401 | Missing, invalid or expired token |
| 403 | Signed in, but this role or user may not do this (includes suspended accounts) |
| 404 | Not found, or another user's private item (notifications) |
| 409 | Valid request, wrong state (e.g. assigning a cancelled pickup, verifying twice, reward out of stock) |
| 422 | Validation failed, or a business rule failed on input (insufficient points, below 2 kg minimum) |
| 429 | Rate limited |

## Endpoints

Legend: **P** = public, **A** = any signed-in user, **M** = member, **O** = operator, **Ad** = admin.

### Health and auth

| Method | Path | Who | Notes |
|---|---|---|---|
| GET | `/` | P | API info, incl. whether dev auth is active |
| POST | `/dev/login` | P (local only) | `{ "email" }` → `{ token, token_type, expires_at, user }`. **Not registered unless APP_ENV is local/testing and ECO_DEV_AUTH=true** |
| GET | `/me` | A | Current user + `points_balance` |

### Users

| Method | Path | Who | Notes |
|---|---|---|---|
| GET | `/users` | Ad | Paginated. `?role=member\|operator\|admin&status=&search=` Includes `points_balance` |
| POST | `/users` | Ad | `{ name, email, phone?, role, status?, profile_image? }` |
| GET | `/users/{id}` | Ad, self | |
| PUT | `/users/{id}` | Ad, self | Self: `name, phone, profile_image`. Admin (on others): also `email, role, status` |
| DELETE | `/users/{id}` | Ad | 409 if the user has any recycling history. Suspend instead |

### Recycling centres and categories

| Method | Path | Who | Notes |
|---|---|---|---|
| GET | `/centres` | P | `?search=` `?category_id=` or `?category=Plastic` `?lat=&lng=` (adds `distance_km`, nearest first). Admin `?status=all` includes inactive |
| GET | `/centres/{id}` | P | Inactive centres are 404 unless admin |
| POST | `/centres` | Ad | `{ centre_name, address, latitude, longitude, phone?, opening_hours?, description?, image_url?, status?, category_ids?: [] }` |
| PUT | `/centres/{id}` | Ad | Any subset of the above |
| DELETE | `/centres/{id}` | Ad | |
| GET | `/categories` | P | Active only (admin `?status=all`) |
| GET | `/categories/{id}` | P | |
| POST | `/categories` | Ad | `{ category_name, points_per_kg, co2_saved_per_kg?, icon?, description?, status? }` |
| PUT | `/categories/{id}` | Ad | |
| DELETE | `/categories/{id}` | Ad | 409 if used by any pickup. Set inactive instead |

### Pickup requests

| Method | Path | Who | Notes |
|---|---|---|---|
| GET | `/pickups` | A | Paginated, scoped by role: member sees own, operator sees assigned, admin sees all. `?status=pending,approved&search=&from=&to=`; admin also `?user_id=&operator_id=` |
| POST | `/pickups` | M | See body below. Total estimated weight must be ≥ 2 kg |
| GET | `/pickups/{id}` | owner, assigned operator, Ad | Full detail incl. `items`, `images`, `assignment`, `collection`, `timeline`, `estimated_points`, `points_awarded` |
| PUT | `/pickups/{id}` | owner | Only while `pending`. Same fields as POST, all optional; `items` and `images` replace the existing ones |
| PUT | `/pickups/{id}/status` | see below | `{ status, reason? }`. Only `approved`, `rejected` and `cancelled` can be set here |
| DELETE | `/pickups/{id}` | owner, Ad | Owner: pending/cancelled. Admin: also rejected. Never once collected |
| POST | `/pickups/{id}/assign` | Ad | `{ operator_id }`. Pickup must be `approved` (or `assigned`, to reassign) |
| PUT | `/pickups/{id}/collect` | assigned O | `{ items: [{category_id, actual_weight}] }` **or** `{ actual_weight }` (split by the estimates), plus `verification_notes?`, `verification_image?` |

POST `/pickups` body:

```json
{
  "collection_address": "No. 12, Jalan Demo 3/5, Seksyen 3, Shah Alam",
  "latitude": 3.0733, "longitude": 101.5185,
  "preferred_date": "2026-12-10",
  "preferred_time": "10:00 AM – 12:00 PM",
  "notes": "Leave at the gate",
  "items": [ { "category_id": 1, "estimated_weight": 3 }, { "category_id": 2, "estimated_weight": 2 } ],
  "images": [ "https://…/photo.jpg" ]
}
```

`images` / `verification_image` / `image_url` / `profile_image` must be `http(s)://` URLs or `s3://bucket/key` references. **No files are uploaded to or stored in MySQL.**

**Status transitions** (`PUT /pickups/{id}/status`):

| Actor | Allowed |
|---|---|
| Admin | pending → approved · pending/approved/assigned → rejected (reason required) · pending/approved/assigned → cancelled |
| Owner member | pending/approved → cancelled |
| Assigned operator | assigned → rejected (reason required, "unable to collect") |

`assigned`, `collected`, `verified` and `completed` are reached only via `/assign`, `/collect` and `/collections/{id}/verify`.

### Operators and collections

| Method | Path | Who | Notes |
|---|---|---|---|
| GET | `/operators` | Ad | With `active_jobs` and `completed_jobs` counts |
| GET | `/operators/{id}/assignments` | Ad, that O | Paginated. `?status=assigned,collected` |
| GET | `/operators/{id}/assignments/{pickupId}` | Ad, that O | 404 if not assigned to that operator |
| GET | `/collections` | Ad, O (own) | Paginated. `?verification_status=pending\|approved\|rejected` |
| GET | `/collections/{id}` | Ad, owning O | Record + full pickup |
| POST | `/collections/{id}/verify` | Ad | `{ decision: "approved"\|"rejected", notes? }`. Notes are required when rejecting. **Approval awards points and completes the pickup in one transaction** |

### Rewards

| Method | Path | Who | Notes |
|---|---|---|---|
| GET | `/rewards` | P | Active only. `?type=recycling_voucher\|merchandise\|shopping_voucher\|lifestyle`. Each item has `available` |
| GET | `/rewards/{id}` | P | |
| POST / PUT / DELETE | `/rewards[/{id}]` | Ad | `{ reward_name, reward_type, points_required, quantity_available, partner?, description?, image_url?, status? }`. DELETE is 409 once redeemed |
| POST | `/rewards/{id}/redeem` | M | 201 → `{ redemption: {voucher_code, …}, points_balance }`. 422 insufficient points · 409 inactive/out of stock |
| GET | `/users/{id}/rewards` | Ad, self | `{ points_balance, total_earned, total_redeemed, redemptions[] }` |
| GET | `/users/{id}/rewards/history` | Ad, self | Paginated ledger. `?type=earned\|redeemed\|adjustment` |
| GET | `/reward-transactions` | Ad | Paginated full ledger. `?type=&user_id=` |

### Notifications and dashboard

| Method | Path | Who | Notes |
|---|---|---|---|
| GET | `/notifications` | A | Paginated, own only. `?unread=1`. `data.unread_count` included |
| PUT | `/notifications/{id}/read` | A | 404 for someone else's notification |
| PUT | `/notifications/read-all` | A | `{ updated: n }` |
| GET | `/dashboard/summary` | Ad | Counts by status, kg collected (total and by category), points issued and redeemed |

## Reward rules (as implemented)

* Points are created **only** inside the admin verification transaction, after the pickup reaches `verified`.
* Points = Σ over categories of (verified kg × `points_per_kg`), rounded to the nearest integer.
* Every movement is a row in `reward_transactions`. Balance = `SUM(points)` (redemptions are stored as negative).
* Duplicate awards are blocked three ways: the pickup must be `collected` with a `pending` record (otherwise 409), `awardForPickup()` is idempotent, and there is a unique DB index on `(pickup_request_id, transaction_type)`.
* Redemption locks the member row and the reward row (`SELECT … FOR UPDATE`), checks stock and balance, decrements stock, and writes the redemption and the negative transaction in one DB transaction.
* Rejected or cancelled pickups never reach the award step.
