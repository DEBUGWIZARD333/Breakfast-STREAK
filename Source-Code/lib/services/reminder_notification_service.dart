import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/user_preferences.dart';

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

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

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
    if (kIsWeb) return false;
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
    if (!_initialized || kIsWeb) return;
    for (var weekday = 1; weekday <= 7; weekday++) {
      await _plugin.cancel(id: _baseNotificationId + weekday);
    }
  }

  Future<void> syncWithPreferences(UserPreferences preferences) async {
    if (kIsWeb) return;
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
    final body = greetingName != null && greetingName.isNotEmpty
        ? 'Good morning, $greetingName! Take a moment for breakfast today.'
        : 'Time for a nourishing breakfast to keep your streak going.';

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
