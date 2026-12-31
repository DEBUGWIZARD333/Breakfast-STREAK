import 'package:hive_ce/hive.dart';

import '../models/achievement.dart';
import '../models/daily_breakfast_record.dart';
import '../models/journal_entry.dart';
import '../models/notification_log_entry.dart';
import '../models/user_preferences.dart';

class DailyBreakfastRecordAdapter extends TypeAdapter<DailyBreakfastRecord> {
  @override
  final int typeId = 0;

  @override
  DailyBreakfastRecord read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var index = 0, count = reader.readByte(); index < count; index++)
        reader.readByte(): reader.read(),
    };
    return DailyBreakfastRecord(
      dateKey: fields[0] as String,
      completed: fields[1] as bool,
      updatedAt: DateTime.parse(fields[2] as String),
    );
  }

  @override
  void write(BinaryWriter writer, DailyBreakfastRecord record) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(record.dateKey)
      ..writeByte(1)
      ..write(record.completed)
      ..writeByte(2)
      ..write(record.updatedAt.toIso8601String());
  }
}

class JournalEntryAdapter extends TypeAdapter<JournalEntry> {
  @override
  final int typeId = 1;

  @override
  JournalEntry read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var index = 0, count = reader.readByte(); index < count; index++)
        reader.readByte(): reader.read(),
    };
    final dateKey = fields[1] as String;
    return JournalEntry(
      id: fields[0] as String,
      dateKey: dateKey,
      text: fields[2] as String,
      createdAt: DateTime.parse(fields[3] as String),
      updatedAt: DateTime.parse(fields[4] as String),
      breakfastName: fields[5] as String? ?? '',
      photoPath: fields[6] as String?,
      dailyRecordDateKey: fields[7] as String? ?? dateKey,
    );
  }

  @override
  void write(BinaryWriter writer, JournalEntry entry) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(entry.id)
      ..writeByte(1)
      ..write(entry.dateKey)
      ..writeByte(2)
      ..write(entry.text)
      ..writeByte(3)
      ..write(entry.createdAt.toIso8601String())
      ..writeByte(4)
      ..write(entry.updatedAt.toIso8601String())
      ..writeByte(5)
      ..write(entry.breakfastName)
      ..writeByte(6)
      ..write(entry.photoPath)
      ..writeByte(7)
      ..write(entry.dailyRecordDateKey);
  }
}

class UserPreferencesAdapter extends TypeAdapter<UserPreferences> {
  @override
  final int typeId = 2;

  @override
  UserPreferences read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var index = 0, count = reader.readByte(); index < count; index++)
        reader.readByte(): reader.read(),
    };
    return UserPreferences(
      breakfastReminderEnabled: fields[0] as bool? ?? false,
      reminderHour: fields[1] as int? ?? 8,
      reminderMinute: fields[2] as int? ?? 0,
      displayName: fields[3] as String?,
      weeklyBreakfastGoal: fields[4] as int?,
      hasCompletedSetup: fields[5] as bool? ?? false,
      reminderDays: (fields[6] as List?)?.cast<int>() ??
          UserPreferences.allWeekdays,
      motivationalRemindersEnabled: fields[7] as bool? ?? false,
      joinedAt: fields[8] is String
          ? DateTime.tryParse(fields[8] as String)
          : null,
      themeMode: fields[9] as String? ?? 'light',
    );
  }

  @override
  void write(BinaryWriter writer, UserPreferences preferences) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(preferences.breakfastReminderEnabled)
      ..writeByte(1)
      ..write(preferences.reminderHour)
      ..writeByte(2)
      ..write(preferences.reminderMinute)
      ..writeByte(3)
      ..write(preferences.displayName)
      ..writeByte(4)
      ..write(preferences.weeklyBreakfastGoal)
      ..writeByte(5)
      ..write(preferences.hasCompletedSetup)
      ..writeByte(6)
      ..write(preferences.reminderDays)
      ..writeByte(7)
      ..write(preferences.motivationalRemindersEnabled)
      ..writeByte(8)
      ..write(preferences.joinedAt?.toIso8601String())
      ..writeByte(9)
      ..write(preferences.themeMode);
  }
}

class AchievementAdapter extends TypeAdapter<Achievement> {
  @override
  final int typeId = 3;

  @override
  Achievement read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var index = 0, count = reader.readByte(); index < count; index++)
        reader.readByte(): reader.read(),
    };
    return Achievement(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      unlockedAt: DateTime.parse(fields[3] as String),
    );
  }

  @override
  void write(BinaryWriter writer, Achievement achievement) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(achievement.id)
      ..writeByte(1)
      ..write(achievement.title)
      ..writeByte(2)
      ..write(achievement.description)
      ..writeByte(3)
      ..write(achievement.unlockedAt.toIso8601String());
  }
}

class NotificationLogAdapter extends TypeAdapter<NotificationLogEntry> {
  @override
  final int typeId = 4;

  @override
  NotificationLogEntry read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var index = 0, count = reader.readByte(); index < count; index++)
        reader.readByte(): reader.read(),
    };
    return NotificationLogEntry(
      id: fields[0] as String,
      title: fields[1] as String,
      body: fields[2] as String,
      category: fields[3] as String,
      createdAt: DateTime.parse(fields[4] as String),
    );
  }

  @override
  void write(BinaryWriter writer, NotificationLogEntry entry) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(entry.id)
      ..writeByte(1)
      ..write(entry.title)
      ..writeByte(2)
      ..write(entry.body)
      ..writeByte(3)
      ..write(entry.category)
      ..writeByte(4)
      ..write(entry.createdAt.toIso8601String());
  }
}
