import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_breakfast_record.dart';
import '../repositories/daily_breakfast_repository.dart';

class LegacyBreakfastMigrator {
  const LegacyBreakfastMigrator({
    required this.preferences,
    required this.records,
  });

  static const _legacyCompletedDatesKey = 'breakfast_completed_dates';

  final SharedPreferences preferences;
  final DailyBreakfastRepository records;

  Future<void> migrate() async {
    final dates = preferences.getStringList(_legacyCompletedDatesKey);
    if (dates == null) return;

    final migratedAt = DateTime.now();
    for (final dateKey in dates) {
      DateTime.parse(dateKey);
      if (await records.getByDate(dateKey) == null) {
        await records.save(
          DailyBreakfastRecord(
            dateKey: dateKey,
            completed: true,
            updatedAt: migratedAt,
          ),
        );
      }
    }

    final removed = await preferences.remove(_legacyCompletedDatesKey);
    if (!removed && preferences.containsKey(_legacyCompletedDatesKey)) {
      throw StateError('Could not remove the migrated breakfast data.');
    }
  }
}
