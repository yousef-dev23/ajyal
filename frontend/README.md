# AJYAL — Flutter frontend

Flutter client for **AJYAL (أجيال)**, the community initiatives and volunteer
management system. One codebase targets **Web** and **Android**, in Arabic
(RTL) and English (LTR), with light and dark themes.

## Requirements

- Flutter 3.47+ (Dart 3.13+)
- Chrome for web, Android SDK for Android

## Run

The API base URL is passed at build time. Nothing is hardcoded:

```bash
flutter pub get

# Web, against a local backend
flutter run -d chrome --dart-define=API_URL=http://localhost:3000/api/v1

# Android emulator (the host machine is 10.0.2.2 from the emulator)
flutter run --dart-define=API_URL=http://10.0.2.2:3000/api/v1
```

If `API_URL` is omitted it defaults to `http://localhost:3000/api/v1`.

## Build

```bash
flutter build web --release --dart-define=API_URL=https://<backend-host>/api/v1
flutter build apk --release --dart-define=API_URL=https://<backend-host>/api/v1
```

`web/vercel.json` is copied into `build/web`, so refreshing any page on
Vercel serves the app instead of a 404.

## Quality checks

```bash
dart format .
flutter analyze
flutter test
```

## Architecture

GetX provides state management (`GetxController`, `.obs`, `Obx`), routing
(`GetPage` + `GetMiddleware`) and dependency injection (`Bindings`, `Get.find`).

Data flows one way: **View → Controller → Repository → `ApiClient` (Dio)**.
Widgets never call the API directly.

```
lib/
├── main.dart                 storage init, app-wide bindings, runApp
├── app/
│   ├── ajyal_app.dart        GetMaterialApp: themes, locales, routes
│   ├── bindings/             InitialBinding: permanent services (IoC)
│   ├── config/               build-time config (--dart-define)
│   ├── middlewares/          Auth, Role and Guest route guards
│   ├── navigation/           menu items per role
│   ├── routes/               route names + route table
│   ├── theme/                colors, spacing, light/dark ThemeData
│   └── translations/         ar / en keys
├── core/
│   ├── api/                  ApiClient, ApiException, Paginated<T>
│   ├── controllers/          PaginatedListController (search/filter/sort/paging)
│   ├── extensions/           custom Dart extensions (snackbars, string, date, context)
│   ├── models/               shared enums (UserRole)
│   ├── storage/              SessionStorage (token, user, theme, language)
│   └── utils/                form validators
├── shared/widgets/           reusable UI components
└── features/<feature>/       bindings/ controllers/ data/ models/ views/ widgets/
```

### Session and routing

- The app always starts on the splash route, which validates a stored token
  with `GET /auth/me` before any protected page opens. A refreshed web page
  returns to the page the user was on.
- `AuthMiddleware` protects signed-in routes, `RoleMiddleware` hides routes
  from roles that cannot use them, and `GuestMiddleware` keeps signed-in users
  off the login and register pages. The splash and login pages carry no auth
  guard, so redirects cannot loop.
- A `401` on an authenticated request ends the session and returns to login.
- Role checks in the UI are for usability only. The backend enforces
  permissions.

### Conventions

- All user-facing text uses translation keys (`'save'.tr`). Add every key to
  both `en.dart` and `ar.dart`; a test fails when the two differ.
- Register controllers in a feature `Binding`, never with `Get.put` inside `build`.
- Lists extend `PaginatedListController<T>` and only implement `fetchPage`.
- Show feedback with `Get.success(...)` / `Get.failure(...)`.
- Use `AppSpacing` and the theme's `ColorScheme`, not raw sizes and colors.
