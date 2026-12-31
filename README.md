# Breakfast Habit Streak

> **Platform:** Android, iOS, Web (Flutter)  
> **Latest Release:** `v1.0.0` (built via GitHub Actions `breakfast-habit-streak-android` artifact)  
> **Status:** Completed (Offline-first local app)

---

## Description

Breakfast Habit Streak is a private, offline-first Flutter application that helps users build a consistent morning breakfast routine without accounts, sign-in walls, or cloud tracking. Designed for anyone trying to establish a healthier start to the day, it lets users check off daily breakfast, track current and longest streaks, inspect weekly and monthly progress, log breakfast journal reflections with optional food photos, browse educational morning tips, and schedule local reminder notifications.

All data—daily breakfast records, journal entries, attached photos, user preferences, achievements, and notification history—is persisted locally on the device using Hive CE and app-managed file storage. The UI follows Material 3 with light, dark, and system theme support, responsive layouts, and clear loading, empty, and retryable error states.

---

## Outcome

- **User Impact:** Streamlined morning check-in with immediate streak updates, visual calendar status tracking, and optional local reminders.
- **Functional Deliverable:** Complete Flutter app with launch screen, optional first-use setup, dashboard, monthly calendar, `fl_chart` insights, photo-enabled breakfast journal, chronological activity history, categorized tips, notification history, and local profile/settings.
- **Quality & Reliability:** Verified with `flutter analyze` (0 issues) and `flutter test` (20 unit & widget tests passing), with automated Android APK builds in GitHub Actions.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart |
| **UI & Design** | Material 3 (`AppTheme.light` & `AppTheme.dark`, `design_tokens.dart`, responsive layouts) |
| **Navigation** | `go_router` (`StatefulShellRoute.indexedStack` + secondary routes) |
| **Local Storage / DB** | `hive_ce` & `hive_ce_flutter` via `StorageService` abstraction (`shared_preferences` legacy migration) |
| **Charts** | `fl_chart` (completion trend line chart, weekday consistency, monthly performance) |
| **Media & Device APIs** | `image_picker`, `path_provider`, `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |
| **CI / Release** | GitHub Actions (`.github/workflows/flutter.yml`) |

---

## Key Features

- **Launch & Optional First-Use Setup:** Lightweight branded launch screen (`"Build morning healthy habits"`) followed by an optional, skippable setup screen (display name, reminder time, weekly goal) with zero email, password, or account prompts.
- **Main Dashboard & Daily Tracking:** Friendly time-of-day greeting, prominent **Mark as completed** action, completion timestamp, current/longest streak, completion percentage, weekly progress overview, and retry handling if saving fails.
- **Consistent Status & Streak Engine:** `Completed`, `Missed`, and `Pending` statuses based on local calendar dates (today is never marked missed before the day ends), with DST/timezone-safe calendar-day streak calculations and duplicate-record deduplication.
- **Monthly Calendar & Chronological History:** Interactive monthly grid with green/red/neutral day states, month navigation, selected day details, and a filterable activity history combining check-in status, timestamps, and journal notes.
- **Insights Dashboard (`fl_chart`):** Weekly and monthly summary cards plus real-data charts for 4-week completion trends, weekday consistency, and 4-month performance with clear empty states.
- **Breakfast Journal with Photos:** Create, view, edit, filter, and delete entries with validated breakfast name, description, date, and optional food photos stored in app-managed documents storage (`JournalPhotoStorage`) with type/size validation (`5 MB` max) and orphan cleanup.
- **Daily Tips & Customizable Local Reminders:** Categorized educational tips (Breakfast ideas, Hydration, General nutrition) with a non-medical-advice disclaimer, plus customizable reminder time, preferred weekdays, motivational milestone alerts, and clearable local notification history.

---

## Architecture

```text
Source-Code/lib/
├── core/         # Design tokens (colors, spacing, typography) & light/dark Material 3 themes
├── models/       # BreakfastHabit, DailyBreakfastRecord, JournalEntry, UserPreferences, Achievement, HabitSummary, InsightsChartsData, ActivityHistoryItem, NotificationLogEntry
├── navigation/   # GoRouter configuration & persistent bottom navigation shell
├── repositories/ # Repository interfaces and Hive-backed implementations
├── screens/      # Launch, FirstUseSetup, Home, Calendar, Insights, Journal, ActivityHistory, Tips, Settings, NotificationHistory
├── services/     # BreakfastHabitService, ReminderNotificationService
├── storage/      # StorageService, StorageBox, HiveStorageService, TypeAdapters, JournalPhotoStorage, LegacyBreakfastMigrator
├── utils/        # Local calendar date helpers
└── widgets/      # Reusable cards, buttons, text fields, status badges, and charts
```

---

## Local Data Behavior

- **100% On-Device:** No Firebase, no remote server, and no authentication/account flow.
- **Hive CE Boxes:** `daily_breakfast_records`, `journal_entries`, `user_preferences`, `achievements`, and `notification_history`.
- **App-Managed Photos:** Selected food photos are copied to `<AppDocumentsDirectory>/journal_photos/` and deleted when replaced or when the entry is deleted.
- **Legacy Migration:** Existing `breakfast_completed_dates` from `SharedPreferences` are migrated once into Hive on startup.

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (stable)
- Android Studio / Android SDK & JDK 17 (for local Android builds)
- Git

### Run Locally
```bash
cd Source-Code
flutter pub get
flutter run
```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```
The release APK is generated at `Source-Code/build/app/outputs/flutter-apk/app-release.apk`.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze --no-pub` | PASS (`No issues found!`) |
| Unit & Widget Tests | `flutter test --no-pub` | PASS (`20` tests passed across `streak_calculation_test.dart` & `widget_test.dart`) |
| Release APK Build | `flutter build apk --release` | Built in GitHub Actions (`breakfast-habit-streak-android` artifact); local Windows environment has no Android SDK installed (`flutter doctor`) |

---

## Known Limitations

- **Local Android SDK:** This Windows development environment does not have the Android SDK installed, so the release APK is compiled and uploaded by the GitHub Actions workflow (`.github/workflows/flutter.yml`).
- **Debug Signing in Release Config:** `android/app/build.gradle.kts` currently uses debug signing for release builds until a production keystore is configured.
- **Device-Only Data:** Because there is no cloud sync or account system, uninstalling the app removes all local records and journal photos.
- **Platform Notification Behavior:** Scheduled local notifications require OS notification permission on Android 13+/iOS/macOS; web builds do not schedule OS-level notifications.
