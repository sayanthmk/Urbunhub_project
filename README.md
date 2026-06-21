# UrbunHub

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

| Concern              | Solution                                                                        |
| -------------------- | ------------------------------------------------------------------------------- |
| Dependency Injection | `get_it` + `injectable` (`@LazySingleton`, `@module`)                           |
| Local persistence    | `hive` + `hive_flutter` — one typed box per profile                             |
| Networking           | `dio` + `flutter_secure_storage` auth interceptor                               |
| API serialization    | `json_annotation` + `json_serializable` (codegen)                               |
| Routing              | `go_router` with `StatefulShellRoute.indexedStack`                              |
| Environment          | `envied` — compile-time env vars from `.env`                                    |
| Analytics            | `firebase_analytics` + `firebase_crashlytics`; no-op fallback when unconfigured |
| State                | `provider` `ChangeNotifierProvider` — `WorkspaceController`                     |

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
- `EventsApiService` calls `GET /v2/list?limit=6&page=1` on the Picsum Photos API and
  deserialises via `PhotoDto.fromJson`.

  > **Note:** `retrofit_generator 8.x` has a compile-time incompatibility with Dart 3.11+;
  > the service is therefore a concrete Dio class rather than a generated `@RestApi` abstract
  > class. It will be migrated once the generator is updated (pub.dev/packages/retrofit_generator).

- `EventsRepositoryImpl` takes the first 6 photos and maps each to a `GlobalEvent` with an
  `eventDate` of `(id % 30) + 1` days from today.

---

## Analytics & crash reporting

`AnalyticsService` is an abstract interface with two implementations:

| Class                      | When used                                                   |
| -------------------------- | ----------------------------------------------------------- |
| `FirebaseAnalyticsService` | Firebase initialises successfully (platform config present) |
| `NoOpAnalyticsService`     | Fallback when Firebase is not configured                    |

`main()` calls `Firebase.initializeApp()` inside a try/catch. If it succeeds, `FirebaseAnalyticsService` is registered in the DI container and `FirebaseCrashlytics.instance.recordFlutterFatalError` is wired to `FlutterError.onError`. If it throws (no native config files), `NoOpAnalyticsService` is registered instead and the app continues silently.

**Events logged:**

| Event name        | Trigger                                                                  |
| ----------------- | ------------------------------------------------------------------------ |
| `profile_swapped` | `WorkspaceController.switchProfile()` — parameter `profile: <profileId>` |

**To activate Firebase:**

1. Create a Firebase project at console.firebase.google.com.
2. Install the FlutterFire CLI: `dart pub global activate flutterfire_cli`
3. Run `flutterfire configure` — this generates `lib/firebase_options.dart` and places `google-services.json` / `GoogleService-Info.plist` in the native dirs.
4. Update `main()` to pass `options: DefaultFirebaseOptions.currentPlatform` to `Firebase.initializeApp()`.
5. `firebase_options.dart` is git-ignored; commit the native config files instead.

---

## Environment configuration

Variables are managed with `envied` and read at **compile time** from a `.env` file.

1. Copy `.env.example` to `.env` in the repo root:
   ```
   API_BASE_URL=https://picsum.photos
   ```
2. `.env` is git-ignored. `.env.example` is committed.
3. After editing `.env`, re-run codegen so `env.g.dart` picks up the new values.

---
