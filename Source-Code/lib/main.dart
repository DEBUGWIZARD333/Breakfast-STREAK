import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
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
  runApp(BreakfastHabitApp(repositories: repositories));
}
