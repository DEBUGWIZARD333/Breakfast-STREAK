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

## Checks

```powershell
flutter analyze
flutter test
```

