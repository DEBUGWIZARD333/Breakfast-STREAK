import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'services/reminder_notification_service.dart';
import 'storage/app_repositories.dart';
import 'storage/hive_storage_service.dart';
import 'storage/legacy_breakfast_migrator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repositories = await AppRepositories.open(HiveStorageService());
  final preferences = await SharedPreferences.getInstance();
  await LegacyBreakfastMigrator(
    preferences: preferences,
    records: repositories.dailyBreakfast,
  ).migrate();
  final savedPreferences = await repositories.preferences.load();
  await ReminderNotificationService.instance.syncWithPreferences(
    savedPreferences,
  );
  runApp(BreakfastHabitApp(repositories: repositories));
}
