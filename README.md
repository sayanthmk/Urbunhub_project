# Workspace Engine

A production-grade Flutter application implementing a **Multi-Profile Workspace Engine** with offline-first local data, remote API integration, secure networking, dynamic theming, DI, and analytics.

---

## Architecture overview

The project follows **Clean Architecture** with a **feature-based folder structure**:

```
lib/
  core/
    analytics/        AnalyticsService (abstract) + NoOpAnalyticsService stub
    config/           env.dart — @Envied typed env vars (codegen)
    di/               injection.dart + injection.config.dart (codegen)
    network/          DioClient (NetworkModule), AuthInterceptor
    router/           app_router.dart — go_router config
    storage/          SecureTokenStore — flutter_secure_storage wrapper
    theme/            AppTheme, ProfileTheme (ThemeExtension)
  data/               SampleData — seed content for first-launch Hive boxes
  features/
    <feature>/
      domain/         Abstract repository interfaces, domain entities
      data/           DTOs (@HiveType / @JsonSerializable), repo impls, data sources
      presentation/   Screens
  models/             Immutable domain models (Todo, GlobalEvent, WorkspaceProfile)
  state/              WorkspaceController (ChangeNotifier) — top-level state
```

### Key patterns

| Concern | Solution |
|---|---|
| Dependency Injection | `get_it` + `injectable` (`@LazySingleton`, `@module`) |
| Local persistence | `hive` + `hive_flutter` — one typed box per profile |
| Networking | `dio` + `flutter_secure_storage` auth interceptor |
| API serialization | `json_annotation` + `json_serializable` (codegen) |
| Routing | `go_router` with `StatefulShellRoute.indexedStack` |
| Environment | `envied` — compile-time env vars from `.env` |
| Analytics | `AnalyticsService` abstract interface; stub until Firebase wired |
| State | `provider` `ChangeNotifierProvider` — `WorkspaceController` |

---

## Data models

```dart
// Immutable domain models — never annotated directly.
class WorkspaceProfile { String id, name; Color accent; BrandStyle brandStyle; ... }
class Todo             { String id, text; bool done; }
class GlobalEvent      { int id; String title, description, imageUrl; DateTime eventDate; }
```

DTOs (`TodoDto` via `@HiveType`, `PhotoDto` via `@JsonSerializable`) live in each
feature's `data/dto/` layer and map to/from domain models.

---

## Local storage strategy

- Hive is initialised in `main()` with `Hive.initFlutter()`.
- `HiveTodoRepository` opens **one typed box per profile** (`todos_<profileId>`).
- On first launch the boxes are empty; `init()` seeds them from `SampleData.seedTodos()`.
- Subsequent launches skip seeding (`box.isNotEmpty` guard) — changes persist.
- `WorkspaceController` delegates all todo reads/writes to the repository;
  `getTodos(profileId)` is synchronous (Hive keeps everything in memory after open).

---

## Networking setup

- `Dio` is registered via `NetworkModule` (`@module` injectable) with `Env.apiBaseUrl` as `baseUrl`.
- `AuthInterceptor` (extends `Interceptor`) reads a bearer token from `SecureTokenStore`
  (`flutter_secure_storage`) and sets `Authorization: Bearer <token>` on every outgoing request.
- `SecureTokenStore` writes a demo token on first launch if none is stored.
- `EventsApiService` calls `GET /photos` on JSONPlaceholder and deserialises via `PhotoDto.fromJson`.

  > **Note:** `retrofit_generator 8.x` has a compile-time incompatibility with Dart 3.11+;
  > the service is therefore a concrete Dio class rather than a generated `@RestApi` abstract
  > class. It will be migrated once the generator is updated (pub.dev/packages/retrofit_generator).

- `EventsRepositoryImpl` takes the first 6 photos and maps each to a `GlobalEvent` with an
  `eventDate` of `(id % 30) + 1` days from today.

---

## Environment configuration

Variables are managed with `envied` and read at **compile time** from a `.env` file.

1. Copy `.env.example` to `.env` in the repo root:
   ```
   API_BASE_URL=https://jsonplaceholder.typicode.com
   API_TOKEN=your-api-token-here
   ```
2. `.env` is git-ignored. `.env.example` is committed.
3. After editing `.env`, re-run codegen so `env.g.dart` picks up the new values.

---

## Build instructions

### Prerequisites

- Flutter 3.27+ / Dart 3.6+
- Android SDK or iOS simulator

### Steps

```bash
# 1. Clone and enter the repo
git clone <repo-url>
cd workspace_engine

# 2. Create your local env file
cp .env.example .env          # edit API_TOKEN if needed

# 3. Install dependencies
flutter pub get

# 4. Run code generation (injectable, envied, hive_generator, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# 5. Run the app
flutter run
```

### Running tests

```bash
flutter test
```

### Generated files committed?

Yes — `*.g.dart` and `injection.config.dart` are committed so the project builds
**without requiring a `build_runner` run** after a fresh clone. If you modify any
annotated file, re-run `build_runner build` and commit the updated generated files.

---

## Firebase setup (analytics & crashlytics)

Firebase is **stubbed** in this build. `NoOpAnalyticsService` is registered via DI
and all calls are silent no-ops. To activate:

1. Create a Firebase project at console.firebase.google.com.
2. Add `firebase_core`, `firebase_analytics`, `firebase_crashlytics` to `pubspec.yaml`.
3. Run `flutterfire configure` — generates `firebase_options.dart` (git-ignored).
4. In `main()` call `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
5. Replace `NoOpAnalyticsService` with a `FirebaseAnalyticsService` impl and bind it in DI.
6. Replace the `FlutterError.onError` stub in `main()` with:
   ```dart
   FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
   ```

The `profile_swapped` event is already wired in `WorkspaceController.switchProfile` —
it will flow through to Firebase Analytics as soon as the real service is registered.

---

## Requirement coverage

| # | Requirement | Status |
|---|---|---|
| 1 | Local profiles & todos — Hive, offline-first, per-profile isolation | Done |
| 2 | Global events feed — Dio, json_serializable, cached_network_image | Done |
| 3 | Navigation (go_router), security (interceptor + secure storage), env (envied) | Done |
| 4 | Calendar & dynamic branding — table_calendar, ProfileTheme ThemeExtension | Done |
| 5 | Analytics (profile_swapped) + Crashlytics hook | Done (Firebase stubbed — see above) |
