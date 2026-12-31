import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/notification_log_entry.dart';
import '../models/user_preferences.dart';
import '../repositories/notification_history_repository.dart';
import '../utils/date_utils.dart';

class ReminderNotificationService {
  ReminderNotificationService._();

  static final ReminderNotificationService instance =
      ReminderNotificationService._();

  static const _channelId = 'breakfast_reminders';
  static const _channelName = 'Breakfast Reminders';
  static const _channelDescription =
      'Daily reminders to log your morning breakfast.';
  static const _baseNotificationId = 100;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool enabled = true;

  Future<void> initialize() async {
    if (_initialized || kIsWeb || !enabled) return;

    tzdata.initializeTimeZones();
    await refreshTimeZone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const windowsSettings = WindowsInitializationSettings(
      appName: 'Breakfast Habit Streak',
      appUserModelId: 'BreakfastHabitStreak.App',
      guid: 'b5a8e7c2-4f10-4a9b-8e23-1c4f9a2d0011',
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      windows: windowsSettings,
    );

    await _plugin.initialize(settings: initSettings);
    _initialized = true;
  }

  Future<void> refreshTimeZone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } on Exception {
      // Fallback to default tz.local if platform timezone lookup fails.
    }
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb || !enabled) return false;
    await initialize();

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      return await macos.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return true;
  }

  Future<void> cancelAll() async {
    if (!_initialized || kIsWeb || !enabled) return;
    for (var weekday = 1; weekday <= 7; weekday++) {
      await _plugin.cancel(id: _baseNotificationId + weekday);
    }
  }

  Future<void> syncWithPreferences(
    UserPreferences preferences, {
    NotificationHistoryRepository? history,
  }) async {
    if (kIsWeb || !enabled) return;
    await initialize();
    await refreshTimeZone();
    await cancelAll();

    if (!preferences.breakfastReminderEnabled ||
        preferences.reminderDays.isEmpty) {
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
    );

    final greetingName = preferences.displayName?.trim();
    final body = preferences.motivationalRemindersEnabled
        ? (greetingName != null && greetingName.isNotEmpty
              ? 'Good morning, $greetingName! Every healthy breakfast builds your streak.'
              : 'Start strong today—one nourishing breakfast keeps your streak alive!')
        : (greetingName != null && greetingName.isNotEmpty
              ? 'Good morning, $greetingName! Take a moment for breakfast today.'
              : 'Time for a nourishing breakfast to keep your streak going.');

    for (final weekday in preferences.reminderDays) {
      if (weekday < DateTime.monday || weekday > DateTime.sunday) continue;
      final scheduledDate = _nextInstanceOfWeekdayAndTime(
        weekday: weekday,
        hour: preferences.reminderHour,
        minute: preferences.reminderMinute,
      );
      await _plugin.zonedSchedule(
        id: _baseNotificationId + weekday,
        title: 'Breakfast Habit Streak',
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }

    if (history != null) {
      final now = DateTime.now();
      final logId =
          'daily_schedule_${dateKey(now)}_${preferences.reminderHour}_${preferences.reminderMinute}';
      if (!await history.exists(logId)) {
        await history.record(
          NotificationLogEntry(
            id: logId,
            title: 'Daily breakfast reminder scheduled',
            body: body,
            category: 'daily_reminder',
            createdAt: now,
          ),
        );
      }
    }
  }

  static const _milestones = <int, ({String title, String body})>{
    3: (
      title: '3-day breakfast streak!',
      body: 'Three mornings in a row—your routine is taking shape.',
    ),
    7: (
      title: '7-day breakfast streak!',
      body: 'A full week of nourishing mornings. Keep it going!',
    ),
    14: (
      title: '14-day breakfast streak!',
      body: 'Two weeks strong—healthy mornings are becoming second nature.',
    ),
    30: (
      title: '30-day breakfast streak!',
      body: 'Thirty days of showing up for yourself every morning!',
    ),
    60: (
      title: '60-day breakfast streak!',
      body: 'Two months of steady breakfast habits. Amazing consistency!',
    ),
    100: (
      title: '100-day breakfast streak!',
      body: 'One hundred days! You have built a lasting morning habit.',
    ),
  };

  Future<void> notifyMilestoneIfEligible({
    required int streak,
    required UserPreferences preferences,
    required NotificationHistoryRepository history,
  }) async {
    if (!preferences.motivationalRemindersEnabled) return;

    final milestone = _milestones[streak];
    if (milestone == null) return;

    final dedupeId = 'milestone_$streak';
    if (await history.exists(dedupeId)) return;

    final now = DateTime.now();
    final todayKey = dateKey(now);
    final existingEntries = await history.getAll();
    final alreadySentMotivationalToday = existingEntries.any(
      (entry) =>
          entry.category == 'milestone' &&
          dateKey(entry.createdAt) == todayKey,
    );
    if (alreadySentMotivationalToday) return;

    if (!kIsWeb && enabled) {
      await initialize();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      );
      await _plugin.show(
        id: 200 + streak,
        title: milestone.title,
        body: milestone.body,
        notificationDetails: details,
      );
    }

    await history.record(
      NotificationLogEntry(
        id: dedupeId,
        title: milestone.title,
        body: milestone.body,
        category: 'milestone',
        createdAt: now,
      ),
    );
  }

  tz.TZDateTime _nextInstanceOfWeekdayAndTime({
    required int weekday,
    required int hour,
    required int minute,
  }) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
