# Multi-Profile Workspace Engine — Visual Demo

A Flutter UI demo of a multi-profile workspace app: local profiles with isolated
todos, a read-only global events feed, and a calendar whose styling re-brands
itself based on the selected profile (Corporate vs Creative).

> **Scope note:** This is the **visual / UI layer only**. It is intentionally
> built without the backend stack (no Hive, Retrofit, Firebase, `envied`,
> `flutter_secure_storage`, or `get_it`/`injectable`). State is in-memory and
> events use placeholder images. The "Production path" section below maps each
> demo piece to the real implementation the full assessment asks for.

## Run

```bash
flutter pub get
flutter run
```

Requires Flutter 3.27+ (uses `Color.withValues`). Tested target: Flutter 3.44+.

```bash
flutter test    # runs the controller unit tests
```

## What you can do in the demo

- Tap the avatar (top-right) to switch between Personal, Work, Corporate, and
  Creative profiles. The entire theme re-renders instantly and a snackbar shows
  the simulated `profile_swapped` analytics event.
- Each profile has its own isolated todo list — add, complete, and delete.
- Browse the Global Events feed (images via `cached_network_image`) and open an
  event details screen.
- Open the Calendar tab and switch profiles to watch cells and markers re-style:
  Corporate is sharp/monochrome, Creative is rounded/vibrant.

## Project structure

```
lib/
  main.dart                     entry point, provides WorkspaceController
  app/app.dart                  MaterialApp; rebuilds theme on profile change
  core/theme/
    profile_theme.dart          ThemeExtension carrying branding tokens
    app_theme.dart              builds ThemeData per profile
  models/                       immutable domain models
    workspace_profile.dart
    todo.dart
    global_event.dart
  state/workspace_controller.dart   ChangeNotifier (profiles, todos, analytics log)
  data/sample_data.dart         seed profiles, todos, events
  features/
    shell/home_shell.dart       bottom-nav scaffold
    dashboard/                  Workspace Dashboard
    todos/                      Todo Manager
    events/                     Events feed + Event Details
    calendar/                   Themed table_calendar
    profile/                    Profile switcher bottom sheet
  widgets/profile_avatar.dart
```

## Data models

- `WorkspaceProfile` — immutable; carries identity plus branding tokens (accent,
  corner radius, brand style) that drive the dynamic theme.
- `Todo` — immutable with `copyWith`.
- `GlobalEvent` — `{ id, title, description, imageUrl, eventDate }`, matching the
  assessment spec. Dates are generated programmatically relative to now.

## Dynamic branding

`ProfileTheme` is a `ThemeExtension`. `AppTheme.forProfile()` produces a full
`ThemeData` per profile, and `app.dart` watches the active profile so swapping it
rebuilds `MaterialApp` with new accent colors, corner radii, and the extension.
Screens read tokens via `Theme.of(context).extension<ProfileTheme>()` and the
calendar rebuilds its `CalendarStyle` / marker shapes from those tokens at runtime.

## State management

A single `WorkspaceController extends ChangeNotifier`, exposed with `provider`.
It owns the active profile id, a per-profile todo map (the isolation boundary),
the events list, and an `analyticsLog` that records `profile_swapped` on switch.

## Production path (full assessment)

| Demo piece | Production implementation |
|---|---|
| In-memory todo map | Hive boxes per profile (`hive`, `hive_generator`) |
| `SampleData.events()` | Retrofit service over Dio hitting a real endpoint |
| `provider` + `ChangeNotifier` | `get_it` + `injectable` DI, repositories per feature |
| `Navigator.push` + bottom nav | `go_router` / `auto_route` generated routes |
| Snackbar analytics stub | `firebase_analytics` + `firebase_crashlytics` |
| Hardcoded config | `envied` typed env vars; token via `flutter_secure_storage` + Dio interceptor |

## Notes

- Event images come from `picsum.photos` as stand-ins for an API photo endpoint.
- No persistence: relaunching resets the demo to seed data.
