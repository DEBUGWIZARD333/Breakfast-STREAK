import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:breakfast_habit_streak/app.dart';
import 'package:breakfast_habit_streak/models/achievement.dart';
import 'package:breakfast_habit_streak/models/breakfast_habit.dart';
import 'package:breakfast_habit_streak/models/daily_breakfast_record.dart';
import 'package:breakfast_habit_streak/models/journal_entry.dart';
import 'package:breakfast_habit_streak/models/user_preferences.dart';
import 'package:breakfast_habit_streak/repositories/daily_breakfast_repository.dart';
import 'package:breakfast_habit_streak/screens/calendar_screen.dart';
import 'package:breakfast_habit_streak/screens/home_screen.dart';
import 'package:breakfast_habit_streak/screens/journal_screen.dart';
import 'package:breakfast_habit_streak/screens/notification_history_screen.dart';
import 'package:breakfast_habit_streak/services/breakfast_habit_service.dart';
import 'package:breakfast_habit_streak/services/reminder_notification_service.dart';
import 'package:breakfast_habit_streak/storage/app_repositories.dart';
import 'package:breakfast_habit_streak/storage/hive_storage_service.dart';
import 'package:breakfast_habit_streak/storage/journal_photo_storage.dart';
import 'package:breakfast_habit_streak/storage/legacy_breakfast_migrator.dart';
import 'package:breakfast_habit_streak/storage/storage_box.dart';
import 'package:breakfast_habit_streak/storage/storage_service.dart';
import 'package:breakfast_habit_streak/utils/date_utils.dart';

void main() {
  late _InMemoryStorageService storage;
  late AppRepositories repositories;

  setUp(() async {
    ReminderNotificationService.instance.enabled = false;
    storage = _InMemoryStorageService();
    repositories = await AppRepositories.open(storage);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await repositories.close();
  });

  testWidgets(
    'Launch screen shows branding and navigates directly to home',
    (tester) async {
      await repositories.preferences.save(
        const UserPreferences(hasCompletedSetup: true),
      );

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
      await tester.pump();

      expect(find.byIcon(Icons.wb_sunny_rounded), findsOneWidget);
      expect(find.text('Breakfast Habit Streak'), findsOneWidget);
      expect(find.text('Build morning healthy habits'), findsOneWidget);
      expect(find.text('Log in'), findsNothing);
      expect(find.text('Sign in'), findsNothing);
      expect(find.text('Register'), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    },
  );

  testWidgets(
    'First-use setup allows skipping all fields without account details',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.text('Quick setup'), findsOneWidget);
      expect(find.text('Display name (optional)'), findsOneWidget);
      expect(find.text('Preferred breakfast reminder time'), findsOneWidget);
      expect(find.text('Weekly breakfast goal (optional)'), findsOneWidget);
      expect(find.text('Email'), findsNothing);
      expect(find.text('Password'), findsNothing);
      expect(find.text('Phone number'), findsNothing);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
      final saved = await repositories.preferences.load();
      expect(saved.hasCompletedSetup, isTrue);
      expect(saved.displayName, isNull);
      expect(saved.weeklyBreakfastGoal, isNull);
    },
  );

  testWidgets(
    'First-use setup saves preferences locally and Settings can edit them',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'Alex');
      await tester.tap(find.widgetWithText(ChoiceChip, '5'));
      await tester.scrollUntilVisible(
        find.text('Save & continue'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save & continue'));
      await tester.pumpAndSettle();

      expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
      var saved = await repositories.preferences.load();
      expect(saved.hasCompletedSetup, isTrue);
      expect(saved.displayName, 'Alex');
      expect(saved.weeklyBreakfastGoal, 5);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Alex'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('5 days per week'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('5 days per week'), findsOneWidget);

      await _scrollAndTap(tester, find.widgetWithText(ChoiceChip, '6'));
      await tester.pumpAndSettle();

      saved = await repositories.preferences.load();
      expect(saved.weeklyBreakfastGoal, 6);
    },
  );

  testWidgets('Home screen saves breakfast check-ins and achievements', (
    tester,
  ) async {
    await repositories.preferences.save(
      const UserPreferences(
        hasCompletedSetup: true,
        displayName: 'Sam',
        weeklyBreakfastGoal: 5,
      ),
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sam!'), findsOneWidget);
    expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
    expect(find.text('0 days'), findsNWidgets(2));
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0 of 5 days'), findsOneWidget);
    expect(
      find.text(
        'No breakfasts logged yet. Check in below to begin your first streak.',
      ),
      findsOneWidget,
    );
    await _scrollAndTap(tester, find.text('Mark as completed'));
    await tester.pumpAndSettle();

    final todayKey = dateKey(DateTime.now());
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Breakfast checked off!'), findsOneWidget);
    expect(find.textContaining('Checked off at '), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('100%'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('1 day'), findsNWidgets(2));
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('1 of 5 days'), findsOneWidget);
    final allTodayRecords = (await repositories.dailyBreakfast.getAll())
        .where((record) => record.dateKey == todayKey)
        .toList();
    expect(allTodayRecords.length, 1);
    expect(allTodayRecords.single.completed, isTrue);
    final unlocked = await repositories.achievements.getAll();
    expect(unlocked.single.id, 'first_breakfast');

    // Simulate app restart and verify UI reflects persisted completion data.
    await repositories.close();
    repositories = await AppRepositories.open(storage);

    await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Breakfast checked off!'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Breakfast checked off!'), findsOneWidget);
    expect(find.textContaining('Checked off at '), findsOneWidget);
    expect(find.text('Undo today’s check-in'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Breakfast\nHabit Streak'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('1 day'), findsNWidgets(2));
  });

  testWidgets('Home screen shows retry action when saving check-in fails', (
    tester,
  ) async {
    final failingRepo = _FailingOnceBreakfastRepository(
      repositories.dailyBreakfast,
    );
    final service = BreakfastHabitService(
      dailyBreakfast: failingRepo,
      achievements: repositories.achievements,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          service: service,
          preferencesRepository: repositories.preferences,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, find.text('Mark as completed'));
    await tester.pumpAndSettle();

    expect(find.text('Breakfast checked off!'), findsNothing);
    expect(find.text('Retry'), findsWidgets);

    await tester.tap(find.text('Retry').first);
    await tester.pumpAndSettle();

    expect(find.text('Breakfast checked off!'), findsOneWidget);
    expect(find.textContaining('Checked off at '), findsOneWidget);
  });

  test('BreakfastHabit computes longest streak and completion stats', () {
    final habit = BreakfastHabit([
      '2026-12-26',
      '2026-12-27',
      '2026-12-28',
      '2026-12-30',
      '2026-12-31',
    ]);
    final today = DateTime(2026, 12, 31);

    expect(habit.currentStreak(today), 2);
    expect(habit.longestStreak(), 3);
    expect(habit.weeklyCompletedCount(today), 3);
    expect(habit.completionPercentage(today), 83);

    expect(
      habit.statusOn(DateTime(2026, 12, 31), today),
      BreakfastDayStatus.completed,
    );
    expect(
      habit.statusOn(DateTime(2026, 12, 29), today),
      BreakfastDayStatus.missed,
    );

    final pendingHabit = BreakfastHabit(['2026-12-30']);
    expect(
      pendingHabit.statusOn(today, today),
      BreakfastDayStatus.pending,
    );
    expect(
      pendingHabit.statusOn(DateTime(2027, 1, 1), today),
      BreakfastDayStatus.pending,
    );
  });

  testWidgets('Main tabs and secondary routes use the persistent shell', (
    tester,
  ) async {
    await repositories.preferences.save(
      const UserPreferences(hasCompletedSetup: true),
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(
      find.text('See the small wins that make a morning routine.'),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Notice the progress you are building, one breakfast at a time.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Log in'), findsNothing);
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Password'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
    await _scrollAndTap(tester, find.text('Breakfast journal'));
    await tester.pumpAndSettle();
    expect(find.text('Journal'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await _scrollAndTap(tester, find.text('Breakfast tips'));
    await tester.pumpAndSettle();
    expect(
      find.text('Simple ideas for making breakfast a little easier.'),
      findsOneWidget,
    );
  });

  test(
    'Records, journal, preferences, and achievements survive restart',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'breakfast_habit_hive_test_',
      );
      addTearDown(() => directory.delete(recursive: true));

      var hiveRepos = await AppRepositories.open(
        HiveStorageService(directory: directory.path),
      );
      final savedAt = DateTime.utc(2026, 12, 31, 7);
      await hiveRepos.dailyBreakfast.save(
        DailyBreakfastRecord(
          dateKey: '2026-12-31',
          completed: true,
          updatedAt: savedAt,
        ),
      );
      await hiveRepos.journal.save(
        JournalEntry(
          id: 'entry-1',
          dateKey: '2026-12-31',
          text: 'Oatmeal and berries.',
          createdAt: savedAt,
          updatedAt: savedAt,
        ),
      );
      await hiveRepos.preferences.save(
        const UserPreferences(
          breakfastReminderEnabled: true,
          reminderHour: 7,
          reminderMinute: 30,
          displayName: 'Alex',
          weeklyBreakfastGoal: 5,
          hasCompletedSetup: true,
        ),
      );
      await hiveRepos.achievements.unlock(
        Achievement(
          id: 'first_breakfast',
          title: 'First breakfast',
          description: 'Logged your first breakfast.',
          unlockedAt: savedAt,
        ),
      );

      await hiveRepos.close();
      hiveRepos = await AppRepositories.open(
        HiveStorageService(directory: directory.path),
      );
      addTearDown(hiveRepos.close);

      expect(
        (await hiveRepos.dailyBreakfast.getByDate('2026-12-31'))?.updatedAt,
        savedAt,
      );
      expect((await hiveRepos.journal.getById('entry-1'))?.text, isNotNull);
      final loadedPrefs = await hiveRepos.preferences.load();
      expect(loadedPrefs.breakfastReminderEnabled, isTrue);
      expect(loadedPrefs.displayName, 'Alex');
      expect(loadedPrefs.weeklyBreakfastGoal, 5);
      expect(loadedPrefs.hasCompletedSetup, isTrue);
      expect(
        (await hiveRepos.achievements.getById('first_breakfast'))?.title,
        'First breakfast',
      );
    },
  );

  test(
    'Legacy check-ins are migrated from preferences into Hive once',
    () async {
      SharedPreferences.setMockInitialValues({
        'breakfast_completed_dates': ['2026-12-30'],
      });
      final preferences = await SharedPreferences.getInstance();
      await LegacyBreakfastMigrator(
        preferences: preferences,
        records: repositories.dailyBreakfast,
      ).migrate();

      expect(
        (await repositories.dailyBreakfast.getByDate('2026-12-30'))?.completed,
        isTrue,
      );
      expect(preferences.containsKey('breakfast_completed_dates'), isFalse);
    },
  );

  testWidgets('Calendar supports month navigation and selected day status', (
    tester,
  ) async {
    final now = DateTime.now();
    await repositories.dailyBreakfast.save(
      DailyBreakfastRecord(
        dateKey: dateKey(now),
        completed: true,
        updatedAt: now,
      ),
    );
    final service = BreakfastHabitService(
      dailyBreakfast: repositories.dailyBreakfast,
      achievements: repositories.achievements,
    );

    await tester.pumpWidget(MaterialApp(home: CalendarScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Completed'), findsWidgets);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();

    expect(find.text('No breakfast records for this month yet.'), findsOneWidget);
  });

  testWidgets(
    'Journal validates input, handles missing images, edits, and deletes',
    (tester) async {
      final now = DateTime.now();
      await repositories.journal.save(
        JournalEntry(
          id: 'missing-photo-entry',
          dateKey: dateKey(now),
          breakfastName: 'Toast & eggs',
          text: 'Quick morning meal.',
          photoPath: 'C:/non_existent_path/missing.jpg',
          dailyRecordDateKey: dateKey(now),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: JournalScreen(
            repository: repositories.journal,
            dailyBreakfastRepository: repositories.dailyBreakfast,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Photo unavailable on this device.'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Toast & eggs'), findsOneWidget);
      expect(find.text('Photo unavailable on this device.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Save entry'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save entry'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a breakfast name.'), findsOneWidget);

      await _scrollAndTap(tester, find.byTooltip('Delete entry').first);
      await tester.pumpAndSettle();
      expect(find.text('Delete journal entry?'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Toast & eggs'), findsNothing);
    },
  );

  test('JournalPhotoStorage validates file type and size and cleans up', () async {
    expect(
      () => JournalPhotoStorage.validate(fileName: 'doc.pdf', byteLength: 100),
      throwsFormatException,
    );
    expect(
      () => JournalPhotoStorage.validate(
        fileName: 'big.jpg',
        byteLength: JournalPhotoStorage.maxBytes + 1,
      ),
      throwsFormatException,
    );

    final tempDir = await Directory.systemTemp.createTemp('journal_photo_test_');
    addTearDown(() => tempDir.delete(recursive: true));

    final sourceFile = File('${tempDir.path}/sample.png');
    await sourceFile.writeAsBytes([137, 80, 78, 71]);

    final photoStorage = JournalPhotoStorage(rootDirectory: tempDir);
    final savedPath = await photoStorage.savePhoto(
      entryId: 'entry-1',
      sourcePath: sourceFile.path,
    );
    expect(File(savedPath).existsSync(), isTrue);

    await photoStorage.deletePhoto(savedPath);
    expect(File(savedPath).existsSync(), isFalse);
  });

  testWidgets('Notification history displays entries and clears history', (
    tester,
  ) async {
    await ReminderNotificationService.instance.notifyMilestoneIfEligible(
      streak: 3,
      preferences: const UserPreferences(motivationalRemindersEnabled: true),
      history: repositories.notificationHistory,
    );
    // Duplicate call for the same milestone should not create a second entry.
    await ReminderNotificationService.instance.notifyMilestoneIfEligible(
      streak: 3,
      preferences: const UserPreferences(motivationalRemindersEnabled: true),
      history: repositories.notificationHistory,
    );

    final entries = await repositories.notificationHistory.getAll();
    expect(entries.length, 1);

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationHistoryScreen(
          repository: repositories.notificationHistory,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('3-day breakfast streak!'), findsOneWidget);
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No notification history yet.'),
      findsOneWidget,
    );
    expect(await repositories.notificationHistory.getAll(), isEmpty);
  });
}

class _FailingOnceBreakfastRepository implements DailyBreakfastRepository {
  _FailingOnceBreakfastRepository(this._inner);

  final DailyBreakfastRepository _inner;
  bool _failedOnce = false;

  @override
  Future<void> delete(String dateKey) => _inner.delete(dateKey);

  @override
  Future<List<DailyBreakfastRecord>> getAll() => _inner.getAll();

  @override
  Future<DailyBreakfastRecord?> getByDate(String dateKey) =>
      _inner.getByDate(dateKey);

  @override
  Future<void> save(DailyBreakfastRecord record) async {
    if (!_failedOnce) {
      _failedOnce = true;
      throw Exception('Disk write failed');
    }
    await _inner.save(record);
  }
}

class _InMemoryStorageService implements StorageService {
  final Map<String, Map<String, Object?>> _boxes = {};

  @override
  Future<void> initialize() async {}

  @override
  Future<StorageBox<T>> openBox<T>(String name) async {
    final store = _boxes.putIfAbsent(name, () => <String, Object?>{});
    return _InMemoryStorageBox<T>(store);
  }

  @override
  Future<void> close() async {}
}

class _InMemoryStorageBox<T> implements StorageBox<T> {
  _InMemoryStorageBox(this._store);

  final Map<String, Object?> _store;

  @override
  T? get(String key) => _store[key] as T?;

  @override
  List<T> getAll() => _store.values.cast<T>().toList();

  @override
  Future<void> put(String key, T value) async {
    _store[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }
}

Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await Scrollable.ensureVisible(
    tester.element(finder),
    alignment: 0.3,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
}
