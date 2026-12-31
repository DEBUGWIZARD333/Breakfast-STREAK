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
import 'package:breakfast_habit_streak/screens/home_screen.dart';
import 'package:breakfast_habit_streak/services/breakfast_habit_service.dart';
import 'package:breakfast_habit_streak/storage/app_repositories.dart';
import 'package:breakfast_habit_streak/storage/hive_storage_service.dart';
import 'package:breakfast_habit_streak/storage/legacy_breakfast_migrator.dart';
import 'package:breakfast_habit_streak/utils/date_utils.dart';

void main() {
  late Directory directory;
  late HiveStorageService storage;
  late AppRepositories repositories;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('breakfast_habit_test_');
    storage = HiveStorageService(directory: directory.path);
    repositories = await AppRepositories.open(storage);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await repositories.close();
    await directory.delete(recursive: true);
  });

  testWidgets(
    'Launch screen shows branding and navigates directly to home',
    (tester) async {
      await tester.runAsync(() async {
        await repositories.preferences.save(
          const UserPreferences(hasCompletedSetup: true),
        );
      });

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
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'Alex');
      await tester.tap(find.widgetWithText(ChoiceChip, '5'));
      await tester.ensureVisible(find.text('Save & continue'));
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
      expect(find.text('5 days per week'), findsOneWidget);

      await tester.ensureVisible(find.widgetWithText(ChoiceChip, '6'));
      await tester.tap(find.widgetWithText(ChoiceChip, '6'));
      await tester.pumpAndSettle();

      saved = await repositories.preferences.load();
      expect(saved.weeklyBreakfastGoal, 6);
    },
  );

  testWidgets('Home screen saves breakfast check-ins and achievements', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await repositories.preferences.save(
        const UserPreferences(
          hasCompletedSetup: true,
          displayName: 'Sam',
          weeklyBreakfastGoal: 5,
        ),
      );
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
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
    expect(find.text('Mark as completed'), findsOneWidget);

    await tester.ensureVisible(find.text('Mark as completed'));
    await tester.tap(find.text('Mark as completed'));
    await tester.pumpAndSettle();

    final todayKey = dateKey(DateTime.now());
    expect(find.text('1 day'), findsNWidgets(2));
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('1 of 5 days'), findsOneWidget);
    expect(find.text('Breakfast checked off!'), findsOneWidget);
    expect(find.textContaining('Checked off at '), findsOneWidget);
    final allTodayRecords = (await repositories.dailyBreakfast.getAll())
        .where((record) => record.dateKey == todayKey)
        .toList();
    expect(allTodayRecords.length, 1);
    expect(allTodayRecords.single.completed, isTrue);
    expect(
      (await repositories.achievements.getAll()).single.id,
      'first_breakfast',
    );

    // Simulate app restart and verify UI reflects persisted completion data.
    await tester.runAsync(() async {
      await repositories.close();
      storage = HiveStorageService(directory: directory.path);
      repositories = await AppRepositories.open(storage);
    });

    await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Breakfast checked off!'), findsOneWidget);
    expect(find.textContaining('Checked off at '), findsOneWidget);
    expect(find.text('Undo today’s check-in'), findsOneWidget);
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

    await tester.ensureVisible(find.text('Mark as completed'));
    await tester.tap(find.text('Mark as completed'));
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
  });

  testWidgets('Main tabs and secondary routes use the persistent shell', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await repositories.preferences.save(
        const UserPreferences(hasCompletedSetup: true),
      );
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(BreakfastHabitApp(repositories: repositories));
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
    expect(find.text('Private by default'), findsOneWidget);
    expect(find.text('Log in'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Breakfast\nHabit Streak'), findsOneWidget);
    await tester.ensureVisible(find.text('Breakfast journal'));
    await tester.tap(find.text('Breakfast journal'));
    await tester.pumpAndSettle();
    expect(find.text('Journal'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Breakfast tips'));
    await tester.tap(find.text('Breakfast tips'));
    await tester.pumpAndSettle();
    expect(
      find.text('Simple ideas for making breakfast a little easier.'),
      findsOneWidget,
    );
  });

  test(
    'Records, journal, preferences, and achievements survive restart',
    () async {
      final savedAt = DateTime.utc(2026, 12, 31, 7);
      await repositories.dailyBreakfast.save(
        DailyBreakfastRecord(
          dateKey: '2026-12-31',
          completed: true,
          updatedAt: savedAt,
        ),
      );
      await repositories.journal.save(
        JournalEntry(
          id: 'entry-1',
          dateKey: '2026-12-31',
          text: 'Oatmeal and berries.',
          createdAt: savedAt,
          updatedAt: savedAt,
        ),
      );
      await repositories.preferences.save(
        const UserPreferences(
          breakfastReminderEnabled: true,
          reminderHour: 7,
          reminderMinute: 30,
        ),
      );
      await repositories.achievements.unlock(
        Achievement(
          id: 'first_breakfast',
          title: 'First breakfast',
          description: 'Logged your first breakfast.',
          unlockedAt: savedAt,
        ),
      );

      await repositories.close();
      storage = HiveStorageService(directory: directory.path);
      repositories = await AppRepositories.open(storage);

      expect(
        (await repositories.dailyBreakfast.getByDate('2026-12-31'))?.updatedAt,
        savedAt,
      );
      expect((await repositories.journal.getById('entry-1'))?.text, isNotNull);
      expect(
        (await repositories.preferences.load()).breakfastReminderEnabled,
        isTrue,
      );
      expect(
        (await repositories.achievements.getById('first_breakfast'))?.title,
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
