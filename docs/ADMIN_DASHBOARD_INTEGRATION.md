# Admin dashboard ↔ API integration

`admin_web/` (the Phase 1 HTML/CSS/JS prototype) was **not modified** in Phase 2. It still runs on `data.js` and `localStorage`. The API now provides every endpoint the dashboard needs, and this document shows how to connect it in two stages.

## Stage A: keep the static prototype, call the API (quick)

1. Serve the prototype: `cd admin_web && python -m http.server 8766`. Port 8766 is already in `CORS_ALLOWED_ORIGINS`.
2. Add a small `assets/js/api.js` that does three things:
   * It calls `POST http://127.0.0.1:8000/api/dev/login {"email":"admin@ecocollect.my"}` and keeps the token in `sessionStorage`.
   * It sends `Authorization: Bearer …` and `Accept: application/json` with every request.
   * It unwraps `{success, message, data}`, and shows `message` in the existing `toast()` on failure.
3. Replace the in-memory `api` object in `app.js` (around line 215) with API calls, then re-render from the response:

| Prototype action | API call |
|---|---|
| `api.approve(id)` | `PUT /api/pickups/{id}/status {"status":"approved"}` |
| `api.reject(id, reason)` | `PUT /api/pickups/{id}/status {"status":"rejected","reason":…}` |
| `api.assign(id, opId)` | `POST /api/pickups/{id}/assign {"operator_id":…}` |
| `api.verify(id, kg)` **+** `api.complete(id)` | One call: `POST /api/collections/{collectionId}/verify {"decision":"approved","notes":…}`. The server verifies, awards points and completes atomically. The weight comes from the operator's collection record, so the admin no longer types it |
| reject at verification | `POST /api/collections/{collectionId}/verify {"decision":"rejected","notes":…}` |

4. Replace the page data sources:

| Page | Endpoint |
|---|---|
| Overview / Analytics KPIs | `GET /api/dashboard/summary` |
| Collection Requests | `GET /api/pickups?status=…&search=…` (paginated) |
| Assignments | `GET /api/pickups?status=approved,assigned` + `GET /api/operators` |
| Verification | `GET /api/collections?verification_status=pending` |
| Users | `GET /api/users?role=member` · edit `PUT /api/users/{id}` · suspend `{"status":"suspended"}` |
| Collection Operators | `GET /api/operators` · create `POST /api/users {"role":"operator",…}` |
| Recycling Centres | `GET /api/centres?status=all` · `POST/PUT/DELETE /api/centres/{id}` |
| Recycling Categories | `GET /api/categories?status=all` · `POST/PUT/DELETE /api/categories/{id}` |
| Rewards | `GET /api/rewards?status=all` · `POST/PUT/DELETE /api/rewards/{id}` |
| Reward Transactions | `GET /api/reward-transactions?type=…` |
| Admin Profile | `GET /api/me` · `PUT /api/users/{me}` |

Field names differ from `data.js`, for example `request_code` vs `id`, `collection_address` vs `address`, and `points_awarded` vs `points`. Map them in one `fromApi()` function per entity so the render functions stay unchanged.

## Stage B: migrate to Laravel Blade (target)

The prototype was built to move into Blade with little change. The notes are also in the comment at the top of `admin_web/index.html`.

1. Copy `admin_web/assets/` to `backend/public/admin/assets/` (CSS and icons unchanged).
2. Create `resources/views/admin/layout.blade.php` from the `index.html` shell: sidebar, topbar and `<main>`. The sidebar `NAV` array becomes a Blade `@foreach`.
3. Turn each `pages.x()` template string into a view, `resources/views/admin/{page}.blade.php`. Replace `${…}` with `{{ … }}`, which also gives automatic HTML escaping.
4. Add controllers in `app/Http/Controllers/Admin/` that reuse the **same services** (`PickupService`, `RewardService`). The business rules live in one place, and the web UI and the API cannot diverge.
5. Protect the admin pages with session login plus the `role:admin` middleware. In Phase 3 this becomes Firebase sign-in, exchanged for a session.
6. Forms post to Blade routes, or `fetch()` the existing `/api/*` endpoints for in-place actions (approve, assign, verify).

Keep `admin_web/` as the reference prototype until the Blade version reaches feature parity.
