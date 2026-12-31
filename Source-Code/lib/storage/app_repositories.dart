import '../models/achievement.dart';
import '../models/daily_breakfast_record.dart';
import '../models/journal_entry.dart';
import '../models/notification_log_entry.dart';
import '../models/user_preferences.dart';
import '../repositories/achievement_repository.dart';
import '../repositories/daily_breakfast_repository.dart';
import '../repositories/journal_repository.dart';
import '../repositories/notification_history_repository.dart';
import '../repositories/preferences_repository.dart';
import 'storage_service.dart';

class AppRepositories {
  const AppRepositories({
    required this.storage,
    required this.dailyBreakfast,
    required this.journal,
    required this.preferences,
    required this.achievements,
    required this.notificationHistory,
  });

  final StorageService storage;
  final DailyBreakfastRepository dailyBreakfast;
  final JournalRepository journal;
  final PreferencesRepository preferences;
  final AchievementRepository achievements;
  final NotificationHistoryRepository notificationHistory;

  static Future<AppRepositories> open(StorageService storage) async {
    await storage.initialize();
    final breakfastBox = await storage.openBox<DailyBreakfastRecord>(
      'daily_breakfast_records',
    );
    final journalBox = await storage.openBox<JournalEntry>('journal_entries');
    final preferencesBox = await storage.openBox<UserPreferences>(
      'user_preferences',
    );
    final achievementBox = await storage.openBox<Achievement>('achievements');
    final notificationHistoryBox = await storage.openBox<NotificationLogEntry>(
      'notification_history',
    );

    return AppRepositories(
      storage: storage,
      dailyBreakfast: HiveDailyBreakfastRepository(breakfastBox),
      journal: HiveJournalRepository(journalBox),
      preferences: HivePreferencesRepository(preferencesBox),
      achievements: HiveAchievementRepository(achievementBox),
      notificationHistory: HiveNotificationHistoryRepository(
        notificationHistoryBox,
      ),
    );
  }

  Future<void> close() => storage.close();
}
