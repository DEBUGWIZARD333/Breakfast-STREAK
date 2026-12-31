import '../models/breakfast_habit.dart';
import '../storage/breakfast_habit_storage.dart';

class BreakfastHabitService {
  const BreakfastHabitService(this._storage);

  final BreakfastHabitStorage _storage;

  Future<BreakfastHabit> load() => _storage.load();

  Future<BreakfastHabit> toggleToday() async {
    final habit = await load();
    final updatedHabit = habit.toggle(DateTime.now());
    await _storage.save(updatedHabit);
    return updatedHabit;
  }
}
