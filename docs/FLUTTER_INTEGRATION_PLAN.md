# Flutter ↔ Laravel API integration plan

**Status:** plan only. The Phase 1 screens still run on `Mock*Service` classes and were not modified in Phase 2. This document describes how to switch them to the API with the smallest change.

## 1. Principle: swap the service, not the screens

Phase 1 already routes all data through interfaces in `lib/services/`: `ApiService`, `AuthService` and others. Screens talk to Provider controllers, and controllers talk to these interfaces. Integration therefore means:

1. Add `LaravelApiService implements ApiService` (new file).
2. Choose the implementation in `main.dart`, which is a one-line change:

```dart
final ApiService api = AppConstants.useMockApi ? MockApiService() : LaravelApiService(http);
```

3. Leave the widgets untouched.

## 2. Base URL configuration

`AppConstants.apiBaseUrl` already reads `--dart-define=API_BASE_URL` and defaults to `http://10.0.2.2:8000/api`, which is the Android emulator's address for the host's `php artisan serve`.

| Target | Run with |
|---|---|
| Android emulator | `flutter run` (default works) |
| Chrome / desktop | `flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api` |
| Physical phone (same Wi-Fi) | `php artisan serve --host=0.0.0.0` then `--dart-define=API_BASE_URL=http://<PC-LAN-IP>:8000/api` |

Add `static const useMockApi = bool.fromEnvironment('USE_MOCK_API', defaultValue: true);` so the mock stays the default until the switch is deliberate.

Android blocks cleartext `http://` by default from API 28. For local testing only, add `android:usesCleartextTraffic="true"` to the **debug** manifest (`android/app/src/debug/AndroidManifest.xml`), never the main one.

## 3. Central HTTP client

Create a new file, `lib/services/http/api_client.dart`, that wraps the `http` package (add `http: ^1.2.0`):

* It prefixes every path with `apiBaseUrl`.
* It always sends `Accept: application/json` and `Content-Type: application/json`.
* It sends `Authorization: Bearer <token>` when a token exists, using a `TokenProvider` callback.
* It applies a timeout of 15 s.
* It decodes the envelope `{success, message, data, errors?}`:
  * `success == true`: return `data`.
  * Otherwise, throw `ApiException(status, message, fieldErrors)`.
* It maps socket and timeout errors to `ApiException(0, 'Cannot reach the server')`.

```dart
class ApiException implements Exception {
  final int status;            // 0 = network
  final String message;        // already user-readable (from the API)
  final Map<String, List<String>> fieldErrors;
  bool get isUnauthenticated => status == 401;
  bool get isForbidden => status == 403;
  bool get isConflict => status == 409;
  bool get isValidation => status == 422;
}
```

## 4. Authentication headers

| Phase | Token source |
|---|---|
| 2 (now) | `POST /dev/login {email}` returns `data.token`. `MockAuthService.signIn` becomes `DevAuthService.signIn(email, _)`. The password is ignored, so label the screen "Development sign-in". |
| 3 | `FirebaseAuth.instance.currentUser!.getIdToken()` is sent as the Bearer token. The backend maps `sub` to `users.firebase_uid`. |

Store the token with `flutter_secure_storage`, not `shared_preferences`. On any `401`:

1. Clear the token.
2. Send the user to the login route. `AuthController.signOut()` already exists, and GoRouter's redirect handles the rest.

## 5. JSON serialization and model mapping

Add `fromJson` factories to the existing models. No code generation is needed; the models are small. The table lists the mapping points that need care:

| Flutter (Phase 1) | API | Note |
|---|---|---|
| `PickupRequest.id` (String) | `id` (int) | Use `json['id'].toString()`. Show `request_code` (e.g. `EC-00012`) as the display id |
| `memberName / memberPhone` | `member.name / member.phone` | |
| `items[].categoryId` = slug (`'plastic'`) | `items[].category_id` (int) | Categories are fetched once. Map by `category.icon`, which the seeder sets to the same slug (`plastic`, `paper`, …), or switch the app to numeric ids |
| `scheduledDate` / `timeSlot` | `preferred_date` (`Y-m-d`) / `preferred_time` | |
| `address` | `collection_address` | |
| `history: Map<PickupStatus, DateTime>` | `timeline: [{status, at, note}]` | Fold the list into the map (last entry per status wins) |
| `operatorId/Name/Phone` | `assignment.operator_id/operator_name/operator_phone` | |
| `actualKg` | `actual_weight` | |
| `pointsEarned` | `points_awarded` | Before verification, show `estimated_points` |
| `rejectionReason` | `status_reason` | |
| `photoPaths` (local files) | `images[].image_url` | See §7 |
| `PickupStatus` enum | `status` string | **Add `cancelled`** to the Flutter enum; the API can return it |
| `PointsTxType {earned, redeemed}` | `transaction_type` | **Add `adjustment`** (demo starting balance, manual corrections) |
| `Reward.stock` / `name` | `quantity_available` / `reward_name` | `type` uses the same snake-case values as `RewardType` |
| `UserModel.fullName` | `name` | `address` is per pickup in the API, not per user. Keep it as a local "default address" preference |

Parse decimals with `(json['x'] as num?)?.toDouble()`. Laravel returns floats, but `0` arrives as an int.

## 6. Loading and error states

The controllers already expose `isLoading`, and screens already use `ShimmerBox` and `EmptyState`. Use this pattern in each controller:

```dart
Future<void> load() async {
  _loading = true; _error = null; notifyListeners();
  try { _items = await api.getPickups(); }
  on ApiException catch (e) { _error = e.message; if (e.isUnauthenticated) auth.signOut(); }
  finally { _loading = false; notifyListeners(); }
}
```

| Response | UI behaviour |
|---|---|
| 422 with `fieldErrors` | Show under the matching form fields (e.g. `items.0.estimated_weight`) |
| 409 | Show `message` in a SnackBar. The API messages are written for end users ("Insufficient points: you have 100, this reward needs 500.") |
| Network (status 0) | Show a retry button in `EmptyState` |

## 7. Images (Phase 2 limitation)

The API stores image **references** only. In Phase 2 there is no upload endpoint, because uploads go to S3 in Phase 3. Until then:

* Send `images: []` (or omit it) when creating a pickup, and keep local `photoPaths` on the device for display.
* In Phase 3:
  1. Request a pre-signed S3 PUT URL (new Laravel endpoint).
  2. Upload directly from the phone.
  3. Send the resulting `s3://bucket/key` or HTTPS URL in `images[]` / `verification_image`.

## 8. Endpoint mapping for `ApiService`

| `ApiService` method | Call |
|---|---|
| `getCategories()` | `GET /categories` |
| `getCentres()` | `GET /centres?lat=&lng=` (when location is known) |
| `getPickups()` | `GET /pickups?per_page=50` (member: own; operator: assigned) |
| `createPickup(r)` | `POST /pickups` |
| `updatePickup(r)` | `PUT /pickups/{id}` (pending only) or `PUT /pickups/{id}/status` for cancel |
| `getRewards()` | `GET /rewards` |
| `getLedger()` | `GET /users/{me}/rewards/history` |
| `addLedgerEntry(tx)` | **Remove.** The client never creates points. Redemption becomes `redeemReward(id)` → `POST /rewards/{id}/redeem` |
| `getNotifications()` | `GET /notifications` |
| `updateProfile(u)` | `PUT /users/{me}` |
| *(operator)* job list / complete | `GET /operators/{me}/assignments`, `PUT /pickups/{id}/collect` |

`CollectionController.advance/markCollected` and `RewardController.credit` currently change state on the device. After the switch they must call the API and then refresh from the response. Points must come only from the server.

## 9. Suggested order of work

1. `api_client.dart` + `ApiException` + `LaravelApiService` read-only methods (categories, centres, rewards). These are public and need no login.
2. Dev login → token storage → `/me`.
3. Pickups: list, detail, create, cancel.
4. Operator: assignments + collect.
5. Rewards balance, history, redeem; notifications.
6. Remove `addLedgerEntry` and local point crediting.
