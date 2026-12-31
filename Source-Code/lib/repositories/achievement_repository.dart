import '../models/achievement.dart';
import '../storage/storage_box.dart';

abstract interface class AchievementRepository {
  Future<Achievement?> getById(String id);

  Future<List<Achievement>> getAll();

  Future<void> unlock(Achievement achievement);
}

class HiveAchievementRepository implements AchievementRepository {
  const HiveAchievementRepository(this._box);

  final StorageBox<Achievement> _box;

  @override
  Future<Achievement?> getById(String id) async => _box.get(id);

  @override
  Future<List<Achievement>> getAll() async {
    final achievements = _box.getAll()
      ..sort((a, b) => a.unlockedAt.compareTo(b.unlockedAt));
    return achievements;
  }

  @override
  Future<void> unlock(Achievement achievement) async {
    if (await getById(achievement.id) != null) return;
    await _box.put(achievement.id, achievement);
  }
}
