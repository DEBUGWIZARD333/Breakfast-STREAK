import '../models/daily_breakfast_record.dart';
import '../storage/storage_box.dart';

abstract interface class DailyBreakfastRepository {
  Future<DailyBreakfastRecord?> getByDate(String dateKey);

  Future<List<DailyBreakfastRecord>> getAll();

  Future<void> save(DailyBreakfastRecord record);

  Future<void> delete(String dateKey);
}

class HiveDailyBreakfastRepository implements DailyBreakfastRepository {
  const HiveDailyBreakfastRepository(this._box);

  final StorageBox<DailyBreakfastRecord> _box;

  @override
  Future<DailyBreakfastRecord?> getByDate(String dateKey) async =>
      _box.get(dateKey);

  @override
  Future<List<DailyBreakfastRecord>> getAll() async {
    final records = _box.getAll()
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    return records;
  }

  @override
  Future<void> save(DailyBreakfastRecord record) =>
      _box.put(record.dateKey, record);

  @override
  Future<void> delete(String dateKey) => _box.delete(dateKey);
}
