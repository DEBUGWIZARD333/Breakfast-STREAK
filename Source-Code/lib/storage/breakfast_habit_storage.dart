import 'package:shared_preferences/shared_preferences.dart';

import '../models/breakfast_habit.dart';

class BreakfastHabitStorage {
  const BreakfastHabitStorage(this._preferences);

  static const _completedDatesKey = 'breakfast_completed_dates';

  final SharedPreferences _preferences;

  Future<BreakfastHabit> load() async {
    final dates = _preferences.getStringList(_completedDatesKey) ?? const [];
    return BreakfastHabit(dates);
  }

  Future<void> save(BreakfastHabit habit) async {
    final saved = await _preferences.setStringList(
      _completedDatesKey,
      habit.completedDates.toList()..sort(),
    );
    if (!saved) {
      throw Exception('Could not save the breakfast check-in.');
    }
  }
}
