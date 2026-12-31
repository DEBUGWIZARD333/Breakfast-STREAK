# Breakfast Habit Streak

A small Flutter app for checking off breakfast and building a daily streak. Check-ins
are stored locally on the device; the starter app has no login, registration, or
account screens.

## Run

```powershell
flutter pub get
flutter run
```

Android, iOS, and web platform folders are included. Building for iOS requires
macOS and Xcode.

## Structure

```text
lib/
├── core/       # App theme and shared setup
├── models/     # Breakfast habit data
├── screens/    # App screens
├── services/   # Habit operations
├── storage/    # Local persistence
├── utils/      # Date helpers
└── widgets/    # Reusable UI components
```

The shared Material 3 palette, typography, spacing, radii, shadows, and icon
sizes live in `lib/core/design_tokens.dart`. `lib/core/app_theme.dart` applies
them to the theme; reusable cards, buttons, and text fields live in `lib/widgets/`.

## Checks

```powershell
flutter analyze
flutter test
```

GitHub Actions runs analysis and tests, builds the Android release APK, and
checks an unsigned iOS build on pushes and pull requests to `main`.

