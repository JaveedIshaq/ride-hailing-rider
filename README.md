# Rider — ride-hailing rider app (Flutter)

The rider side of a ride-hailing app: choose pickup and destination, compare ride categories with fare and driver ETA, book, watch the driver arrive live, ride, and get a fare summary. It handles all seven edge cases in the brief, from losing internet during booking to cancelling a completed ride.

It runs **with no backend and no API keys**. An in-app mock server sits *below* Dio, and a simulated WebSocket moves rides along. The real network stack (auth, retries, timeouts, error mapping) therefore runs exactly as it would against a real server. Pointing the app at a real backend is a configuration change.

**Try it without building:** [Android APK and a 2-minute demo video from a real phone](https://github.com/JaveedIshaq/ride-hailing-rider/releases/tag/v1.0.0) (Release v1.0.0). The iOS simulator recording is at [`docs/demo.mp4`](docs/demo.mp4).

<p>
<img src="docs/screenshots/02-home.png" width="180">
<img src="docs/screenshots/04-ride-category-fare-eta.png" width="180">
<img src="docs/screenshots/08-live-tracking.png" width="180">
<img src="docs/screenshots/09-ride-summary.png" width="180">
</p>

---

## Contents
1. [Setup and run](#1-setup-and-run)
2. [Tests](#2-tests)
3. [Architecture](#3-architecture)
4. [API contract (REST + WebSocket)](#4-api-contract)
5. [Ride lifecycle](#5-ride-lifecycle)
6. [Edge cases and how to trigger them](#6-edge-cases)
7. [How duplicate and inconsistent ride states are prevented](#7-how-duplicate-and-inconsistent-ride-states-are-prevented)
8. [Screens](#8-screens)
9. [Known limitations and future work](#9-known-limitations-and-future-work)
10. [AI tools disclosure](#10-ai-tools-disclosure)

---

## 1. Setup and run

**Requirements:** Flutter 3.50 (stable), Dart 3.14, Xcode (iOS) or Android Studio (Android).

```bash
flutter pub get
flutter run                     # fake backend, no .env needed
```

Generated code (`*.freezed.dart`, `*.g.dart`) is committed, so the app runs right after cloning. To regenerate it:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Configuration
Values are read at build time. Copy `.env.example` to `.env` (git-ignored) and run with `flutter run --dart-define-from-file=.env`.

| Key | Default | Meaning |
|---|---|---|
| `BACKEND` | `fake` | `fake` = in-app mock server + simulated socket. `rest` = real backend |
| `API_BASE_URL` | `https://mock.rider.local/api` | REST base URL (rest only) |
| `WS_URL` | — | WebSocket URL for ride events (rest only) |
| `LOCATION_STALE_SECONDS` | `10` | Seconds without a driver location before "location delayed" |

### Developer panel
With the fake backend, a small **DEV** chip sits in the top-right corner. It switches on each failure and scenario (offline, timeout, 500, malformed JSON, driver cancels, location stops, late events, connection drop, background, and complete-on-server). See [section 6](#6-edge-cases). It is compiled out of normal release builds. The reviewer APK keeps it on with `flutter build apk --release --dart-define=DEV_PANEL=true`.

## 2. Tests

```bash
flutter test          # 78 unit, widget and flow tests (~10 s)
flutter analyze       # no issues
```

| Area | File(s) | What it proves |
|---|---|---|
| Status transitions | `test/features/ride/domain/ride_status_test.dart` | Allowed moves only, no skipping, a finished ride never changes, driver cancel → searching |
| Fare estimation | `test/features/ride/domain/fare_calculator_test.dart` | Base + km + minutes, minimum fare, surge bounds, trip time |
| Models | `test/features/ride/data/models_test.dart` | JSON round-trip; unknown status or missing id is rejected |
| API + error handling | `test/features/ride/data/ride_repository_test.dart` | 401/404/409/500/timeout/offline/malformed → the right `AppException`; idempotent create; cancel rules |
| Retry | `test/core/network/retry_interceptor_test.dart` | Retries GET and keyed POST, never 4xx, never an unkeyed POST; backoff timing |
| Booking flow + edge cases | `test/features/ride/logic/ride_controller_test.dart` | Full ride to completion; 5 taps → 1 request; offline then Try again → same key, 1 ride; driver cancels; late events ignored; location watchdog; cancel rules; reconnect and resume resync; restore after the app is killed |
| WebSocket | `test/core/realtime/ws_ride_socket_test.dart` | Reconnect with exponential backoff, token + ride id sent, no reconnect after close |
| Widgets (UI) | `test/features/ride/ui/ride_screens_test.dart` | Fare list shows all categories; **Book disabled while booking**; Cancel hidden once started; driver-cancelled notice; delayed and offline banners |
| Navigation | `test/app/router_test.dart`, `test/app/app_smoke_test.dart` | State-driven redirects; app boots splash → home |

Controller tests run the **real** stack (controller → repository → Dio → interceptors → mock server → simulated drivers) in fake time (`fake_async`). A 25-second ride runs in milliseconds.

**On a simulator or device** (drives the whole app through a ride and the edge states, and saves screenshots to `docs/screenshots/`):
```bash
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/ride_flow_test.dart -d <device-id>
```

## 3. Architecture

Riverpod for state and dependency injection; go_router; Dio; freezed + json_serializable; web_socket_channel; flutter_secure_storage; connectivity_plus.

```
lib/
  app/              app root, router (state-driven redirects), start-up flag
  config/           env.dart (BACKEND, API_BASE_URL, WS_URL, LOCATION_STALE_SECONDS)
  core/
    auth/           SessionService: mock token kept in secure storage
    design_system/  black-and-white tokens + theme, shared widgets
    error/          AppException (sealed) + user-facing text
    network/        Dio client, auth + retry interceptors, error mapping,
                    MockRideServer (HttpClientAdapter) + MockRideSimulator, connectivity
    realtime/       RideSocket interface, RideEvent (sealed), FakeRideSocket, WsRideSocket
    storage/        secure storage, shared preferences
  features/ride/
    domain/         RideStatus (the state machine), FareCalculator: pure Dart
    data/           freezed models, RideApi (5 endpoints), RideRepository
    logic/          RideFlowState (sealed), RideController, lifecycle, ActiveRideStore
    ui/             screens + widgets (mock map)
  features/dev/     developer panel (debug only)
```

```
 UI (screens)  ──read state / call methods──►  RideController (Notifier<RideFlowState>)
                                                 │            │
                                   RideRepository│            │RideSocket
                       (errors → AppException)   ▼            ▼
                                             RideApi     Fake / WebSocket
                                                 │            │
                                Dio: Auth → Retry interceptors│
                                                 ▼            │
                          HttpClientAdapter: MockRideServer ◄─┘ (fake)  or  network (rest)
                                   │ owns rides; MockRideSimulator moves them and emits events
```

**Layer rules**
- **UI** only draws `RideFlowState` and forwards taps. It holds no business logic.
- **Logic:** `RideController` decides what happens next.
- **Domain:** `RideStatus` (allowed transitions, `canCancel`) and `FareCalculator` are pure Dart with no Flutter imports.
- **Data:** `RideApi` maps calls to HTTP. `RideRepository` is the boundary where every failure becomes a typed `AppException`, so nothing above it sees Dio.

**Why the fake backend lives *below* Dio.** `MockRideServer` implements Dio's `HttpClientAdapter`, the part that normally sends bytes over the network. A fake repository would bypass the auth interceptor, retries, timeouts and error mapping. This way they all run, and they are tested. The mock server also uses the app's `FareCalculator`, so estimates always match. It owns ride state, so `GET /rides/{id}` returns the truth even when the app missed events.

**State.** There are two separate state machines:
- `RideStatus` is the ride's life on the server.
- `RideFlowState` is where the rider is in the app: `idle | estimating | estimated | booking | active | completed | failed`.

`RideFlowState` is a sealed freezed union, so the app is always in exactly one state, and every `switch` over it is checked by the compiler.

## 4. API contract

All requests send `Authorization: Bearer <token>`. Errors use this shape: `{ "code": "ride_not_cancellable", "message": "..." }`. JSON keys are `snake_case`.

| Method | Path | Body / query | Success | Errors |
|---|---|---|---|---|
| POST | `/api/rides/estimate` | `{pickup:{lat,lng}, destination:{lat,lng}}` | `200 {estimates:[FareEstimate]}` | 401, 422 |
| POST | `/api/rides` | header **`Idempotency-Key`** (required); `{pickup:Place, destination:Place, category}` | `201 Ride` (a repeated key returns `200` with the same ride) | 401, 422 |
| GET | `/api/rides/{id}` | — | `200 Ride` | 401, 404 `ride_not_found` |
| POST | `/api/rides/{id}/cancel` | — | `200 Ride` (`cancelled`; cancelling twice is harmless) | 401, 404, **409 `ride_not_cancellable`** |
| GET | `/api/drivers/nearby` | `?lat=&lng=` | `200 {drivers:[NearbyDriver]}` | 401, 422 |

```jsonc
// Ride
{ "id": "ride_1", "status": "driver_arriving", "category": "mini",
  "pickup": {"id":"p1","name":"Bahria Town Phase 7","address":"...","location":{"lat":33.52,"lng":73.10}},
  "destination": {...},
  "estimate": {"category":"mini","fare":391,"base_fare":120,"distance_fare":196,"time_fare":75,
               "distance_km":4.9,"trip_minutes":15,"driver_eta_minutes":4,"surge":1.0},
  "created_at": "2026-12-10T10:00:00Z",
  "driver": {"id":"drv_1","name":"Ali Raza","rating":4.7,"car_model":"Toyota Corolla",
             "car_color":"Silver","plate":"RIR-1037","location":{"lat":..,"lng":..}},  // null until assigned
  "driver_eta_minutes": 3, "final_fare": null }
```

**WebSocket** (`WS_URL?ride_id=…&token=…`). The server sends:
```jsonc
{"type":"status","status":"driver_assigned","driver":{...},"driver_eta_minutes":4}
{"type":"status","status":"completed","final_fare":391}
{"type":"location","lat":33.52,"lng":73.11,"at":"2026-12-10T10:00:05Z","driver_eta_minutes":3}
```
Messages the app does not understand are dropped, not crashed on.

The mock implementation is [`lib/core/network/mock_ride_server.dart`](lib/core/network/mock_ride_server.dart). Its simulated drivers are in [`mock_ride_simulator.dart`](lib/core/network/mock_ride_simulator.dart).

## 5. Ride lifecycle

```
requested → searching → driver_assigned → driver_arriving → started → completed
                ▲              │                 │
                └──────────────┴─────────────────┘  driver cancels → back to searching
requested / searching / driver_assigned / driver_arriving → cancelled   (rider cancels)
started → completed only (a trip in progress can't be cancelled)
```
`RideStatus.canMoveTo()` ([ride_status.dart](lib/features/ride/domain/ride_status.dart)) is the **only** place that decides whether a change is allowed. The controller, the mock server and the tests all use it.

How the UI reacts to each event:
- **searching:** "Finding your driver…" with a progress bar and Cancel.
- **driver_assigned:** a driver card with name, rating, car and plate.
- **driver_arriving:** the driver marker moves on the map and the sheet shows "Arriving in N min".
- **started:** the Cancel button disappears.
- **completed:** the app moves to the fare summary.

## 6. Edge cases

| # | Edge case | How the app handles it | Trigger it (DEV panel) |
|---|---|---|---|
| 1 | Internet lost during booking | An offline banner appears. Retries use backoff, then the rider sees "No connection" with **Try again**. Try again reuses the **same Idempotency-Key**, so the server returns the same ride if it was created. | Network → *Offline*, then book |
| 2 | Book tapped many times | The button is disabled and shows "Booking…". The controller has an in-flight guard. One Idempotency-Key per attempt. Test: 5 taps → 1 request. | Tap Book fast |
| 3 | Driver cancels after accepting | The ride goes back to `searching` automatically, and the rider sees "Your driver cancelled — Keep searching / Cancel ride". A new driver is assigned at the same price. | *Driver cancels after accepting*, then book |
| 4 | Driver location stops | A watchdog fires after 10 s with no update. The rider sees "Driver location delayed" and the car fades at its last known position. The banner clears when updates return. | *Driver location stops*, then book |
| 5 | App goes to background and returns | On pause, the socket is closed. On resume, `GET /rides/{id}` replaces local state (the server wins), then the app listens again. If the app was killed, the saved ride id restores tracking on the next launch. | *Background the app for 8 s* (or press Home) |
| 6 | Unexpected API response | Models are strict: an unknown status or a missing field throws. The repository turns that into `InvalidResponseException` and the rider sees "We got an unexpected answer" with Try again. It never crashes. | Network → *Malformed JSON* |
| 7 | Rider cancels a completed ride | Cancel is only shown while `status.canCancel`. If the ride finished meanwhile, the server answers **409**, the rider sees "already finished", and the app resyncs, which shows the summary. | *Complete ride on server silently*, then tap Cancel |

Also handled:
- **Timeouts and 5xx:** retried with backoff.
- **Live connection drops:** a "Reconnecting…" banner shows, then the app resyncs (*Drop live connection*).
- **Late or duplicate events:** ignored (*Send late / duplicate events*).
- **Back button during an active ride:** asks "Cancel this ride?". During a trip it explains that the ride can't be cancelled.
- **A second booking:** while a ride is active, the router never lets the rider start another one.

## 7. How duplicate and inconsistent ride states are prevented

**No duplicate rides. There are three layers, and each one catches what the layer before it missed:**
1. **UI:** the Book button is disabled while the state is `booking`.
2. **Controller:** an in-flight guard ignores a second `book()` call. This matters because two taps can land in the same frame, and keyboard actions or tests call `book()` directly.
3. **Server:** every booking attempt carries one `Idempotency-Key`. The retry interceptor resends a POST only when it has that key, and the server returns the first ride for a repeated key. The key is kept after a failure, so Try again is the *same* attempt. It is cleared after success, or when the trip or category changes.

**No inconsistent states:**
- **One judge of status changes:** `RideStatus.canMoveTo()`. A late `driver_arriving` after `completed`, or an old status sent again, is dropped. Repeating the current status is harmless.
- **The server is the source of truth:** after a reconnect, on app resume, after a 409, and on launch, `GET /rides/{id}` replaces local state. Events missed while disconnected can't leave the UI stale.
- **One state at a time:** `RideFlowState` is sealed. The app cannot be "loading + error + active" at once, and screens must handle every state or the code doesn't compile.
- **Navigation follows state:** while a ride is active, the router always shows `/ride`. A completed ride always shows the summary. The back stack can't lead into a stale screen.
- **Only the ride id is persisted, never the ride.** On restart, the app fetches fresh data.

## 8. Screens

| | | | |
|---|---|---|---|
| ![](docs/screenshots/01-splash.png) Splash | ![](docs/screenshots/02-home.png) Home + nearby drivers | ![](docs/screenshots/03-pickup-destination.png) Pickup & destination | ![](docs/screenshots/04-ride-category-fare-eta.png) Category, fare & ETA |
| ![](docs/screenshots/05-booking-confirmation.png) Booking confirmation | ![](docs/screenshots/06-searching-driver.png) Searching for a driver | ![](docs/screenshots/07-driver-assigned.png) Driver assigned | ![](docs/screenshots/08-live-tracking.png) Live tracking |
| ![](docs/screenshots/08b-trip-started.png) Trip started | ![](docs/screenshots/09-ride-summary.png) Ride summary | ![](docs/screenshots/10a-edge-offline-booking.png) Offline while booking | ![](docs/screenshots/10b-edge-location-delayed.png) Location delayed |
| ![](docs/screenshots/10c-edge-driver-cancelled.png) Driver cancelled | ![](docs/screenshots/10d-dev-panel.png) Developer panel | | |

The screen recording of the full flow (iOS simulator) is at [`docs/demo.mp4`](docs/demo.mp4). A 2-minute Android recording of the release APK on a real phone, with every edge case, is attached to [Release v1.0.0](https://github.com/JaveedIshaq/ride-hailing-rider/releases/tag/v1.0.0).

## 9. Known limitations and future work

- **Mock backend.** There is no real server yet. A NestJS backend for the same 5 endpoints and WebSocket gateway is the next step. Switching to it only needs `BACKEND=rest`, `API_BASE_URL` and `WS_URL`.
- **Mock auth.** A token is created on first launch and kept in secure storage. A real app needs login and refresh-token rotation. The 401 hook (`unauthorizedEventsProvider`) is already in place.
- **Map.** The map is a `CustomPaint` placeholder with straight-line distances (haversine) and a simple route. A real app would use Google Maps or Mapbox with a routing API. Only the `MockMap` widget would change.
- **Places.** The picker searches a fixed list of local places. A real app would use a geocoding or places API.
- **Idempotency keys** live in mock-server memory. A real server stores them, with an expiry such as 24 h.
- **Payments** are cash only. There are no ratings or tips, and no ride history.
- **Fonts and i18n.** The app uses the system font with tabular figures; the design specifies Geist. It is English only.
- **Push notifications.** These are not implemented. The app tracks live while open, and resyncs on resume and on launch.

## 10. AI tools disclosure

I used **Claude Code (Anthropic)** as a pair programmer throughout this assessment. It helped with:
- planning the architecture,
- writing most of the code and tests in reviewed batches,
- generating the mock server and simulator,
- drafting this README.

I made the design decisions (Riverpod, the fake backend below Dio, driver-cancel behaviour, the black-and-white design), reviewed every batch, and can explain every part of the code. All tests and the on-device integration test were run locally.
