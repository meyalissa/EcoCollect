# EcoCollect – Smart Community Recycling & Collection Management System

ITT632 Mobile Cloud Computing group project. **Phase 1: complete frontend with mock data.**

*Recycle Today, Sustain Tomorrow.*

| Part | Tech | Location |
|---|---|---|
| Mobile app (members + operators) | Flutter 3.38 · Provider · GoRouter | `lib/` |
| Admin web dashboard (prototype) | HTML · CSS · vanilla JS (Blade-ready) | `admin_web/` |

No real cloud services are initialised in Phase 1. Every integration point
sits behind an interface in `lib/services/` with a mock implementation.

---

## Run it

### Mobile app
```bash
flutter pub get
flutter run                 # Android emulator / device
flutter run -d chrome       # if Android is unavailable
flutter test                # logic tests (booking → points, redemption, auth)
```

### Admin dashboard
Open `admin_web/index.html` through any static server, e.g.
```bash
cd admin_web && python -m http.server 8766   # → http://localhost:8766
```
or place the folder under Laragon's `www` and browse to it.

### Demo accounts
| Role | Email | Password |
|---|---|---|
| Community member | `member@ecocollect.my` | `password123` |
| Collection operator | `operator@ecocollect.my` | `password123` |
| Administrator (web) | `admin@ecocollect.my` | `password123` |

The login screen has one-tap buttons that fill in the mobile demo accounts. New
registrations work for the current session.

---

## Demo journey (one device)

1. Log in as **member** → **Book Collection** → choose materials, add photos,
   address, schedule → **Submit**. The new request appears on Home and in the
   Collection tab as *Pending*.
2. Open the request → **Prototype simulation → Advance** to move it through
   *Approved → Assigned* (this simulates the admin dashboard; the request is
   assigned to the demo operator).
3. Log out, log in as **operator** → the job appears under **Jobs** →
   **Collect** → weigh materials, add a verification photo → **Submit**.
4. Log back in as **member** → open the request → advance *Verified →
   Completed*. Points are credited, the balance updates and a notification arrives.
5. **Rewards** → pick a reward → **Redeem** → confirm → voucher code shown,
   balance reduced.

All mobile state is in memory and shared across logins until the app restarts.
The admin dashboard keeps its own state in browser `localStorage` (reset from
*Admin Profile*); the two prototypes are not connected until the Laravel API exists.

---

## Project structure

```
lib/
  main.dart                    # wires mock services → controllers → app
  core/
    constants/app_constants.dart
    routes/app_routes.dart     # every path in one place
    routes/app_router.dart     # GoRouter, role-based redirects, 2 tab shells
    theme/                     # colours, spacing/radius, Poppins typography, ThemeData
    utils/                     # formatters, form validators
  models/                      # user, category, centre, pickup request, reward, notification
  data/mock_data.dart          # seed data (Shah Alam area)
  services/                    # interfaces + mock implementations
    auth_service.dart          #   → Firebase Authentication
    firebase_service.dart      #   → Firebase Cloud Messaging
    maps_service.dart          #   → Google Maps Platform
    aws_storage_service.dart   #   → Amazon S3 (presigned PUT, direct upload)
    api_service.dart           #   → Laravel REST API + MySQL
  providers/                   # ChangeNotifiers: auth, collections, rewards, notifications
  features/
    authentication/            # splash, welcome, login (+forgot password), register
    dashboard/                 # member shell + home dashboard
    recycling/                 # explore/categories, material detail, centres, centre detail, scan
    collection/                # 5-step booking, booking success, tracking timeline
    history/                   # collection history with status + date filters
    rewards/                   # rewards dashboard, redeem, redemption success
    profile/                   # profile, edit profile, settings
    notifications/
    operator/                  # operator shell, dashboard, jobs, job detail, complete, done
  shared/
    widgets/                   # PrimaryButton, SecondaryButton, CustomTextField, StatusBadge,
                               # PointsCard, RecyclingCategoryCard, RewardCard,
                               # CollectionRequestCard, SectionHeader, CustomBottomNavigation,
                               # EmptyStateWidget, LoadingWidget, MapPlaceholder, EcoIllustration…
    utils/image_pick.dart      # camera/gallery bottom sheet
admin_web/
  index.html
  assets/css/admin.css         # same palette tokens as the app
  assets/js/data.js            # seed data mirroring the app's mock data
  assets/js/app.js             # router, 12 pages, workflow actions, SVG charts
```

---

## Phase 2 integration map

Swap the mock line in `lib/main.dart` for the real implementation; screens do
not change.

| Interface | Phase 2 implementation | Notes |
|---|---|---|
| `AuthService` | `FirebaseAuthService` | Firebase Auth; role/profile from Laravel using the ID token |
| `FirebaseService` | `FcmService` | Register the FCM token with Laravel; map `onMessage` to `AppNotification` |
| `MapsService` + `MapPlaceholder` | `GoogleMapsService` + `GoogleMap` widget | Same marker/selection inputs; directions via the Maps URL already built |
| `AwsStorageService` | `S3StorageService` | Laravel issues a presigned URL; Flutter PUTs the file **directly** to S3 |
| `ApiService` | `LaravelApiService` | Endpoints listed in `api_service.dart`; Laravel never proxies Firebase, Maps or S3 |

Pickup statuses (`pending → approved → assigned → collected → verified → completed`,
plus `rejected`) and the points formula (kg × category rate, scaled to the
verified weight) are the same in the app and the admin prototype.

## Dependencies
`provider`, `go_router`, `google_fonts` (Poppins), `image_picker`, `intl`,
`shared_preferences` (Remember me).
