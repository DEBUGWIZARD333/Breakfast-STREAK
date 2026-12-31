import '../models/breakfast_habit.dart';
import '../models/achievement.dart';
import '../models/daily_breakfast_record.dart';
import '../repositories/achievement_repository.dart';
import '../repositories/daily_breakfast_repository.dart';
import '../utils/date_utils.dart';

class BreakfastHabitService {
  const BreakfastHabitService({
    required this.dailyBreakfast,
    required this.achievements,
  });

  final DailyBreakfastRepository dailyBreakfast;
  final AchievementRepository achievements;

  Future<BreakfastHabit> load() async {
    final records = await dailyBreakfast.getAll();
    final completedRecords = records.where((record) => record.completed);
    return BreakfastHabit(
      completedRecords.map((record) => record.dateKey),
      completedAtByDate: {
        for (final record in completedRecords) record.dateKey: record.updatedAt,
      },
    );
  }

  Future<BreakfastHabit> toggleToday() async {
    final now = DateTime.now();
    final key = dateKey(now);
    final existing = await dailyBreakfast.getByDate(key);
    final record = DailyBreakfastRecord(
      dateKey: key,
      completed: !(existing?.completed ?? false),
      updatedAt: now,
    );
    await dailyBreakfast.save(record);

    final updatedHabit = await load();
    if (record.completed) {
      await _unlockAchievements(updatedHabit);
    }
    return updatedHabit;
  }

  Future<void> _unlockAchievements(BreakfastHabit habit) async {
    final completedCount = habit.completedDates.length;
    final streak = habit.currentStreak(DateTime.now());
    final now = DateTime.now();
    final milestones = <({String id, String title, String description})>[
      if (completedCount >= 1)
        (
          id: 'first_breakfast',
          title: 'First breakfast',
          description: 'Logged your first breakfast.',
        ),
      if (streak >= 3)
        (
          id: 'three_day_streak',
          title: 'Three-day streak',
          description: 'Enjoyed breakfast three days in a row.',
        ),
      if (streak >= 7)
        (
          id: 'seven_day_streak',
          title: 'One-week streak',
          description: 'Enjoyed breakfast seven days in a row.',
        ),
      if (streak >= 30)
        (
          id: 'thirty_day_streak',
          title: 'Thirty-day streak',
          description: 'Enjoyed breakfast thirty days in a row.',
        ),
    ];

    for (final milestone in milestones) {
      await achievements.unlock(
        Achievement(
          id: milestone.id,
          title: milestone.title,
          description: milestone.description,
          unlockedAt: now,
        ),
      );
    }
  }
}
