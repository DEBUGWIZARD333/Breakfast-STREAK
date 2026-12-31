import '../models/journal_entry.dart';
import '../storage/storage_box.dart';

abstract interface class JournalRepository {
  Future<JournalEntry?> getById(String id);

  Future<List<JournalEntry>> getAll();

  Future<List<JournalEntry>> getForDate(String dateKey);

  Future<void> save(JournalEntry entry);

  Future<void> delete(String id);
}

class HiveJournalRepository implements JournalRepository {
  const HiveJournalRepository(this._box);

  final StorageBox<JournalEntry> _box;

  @override
  Future<JournalEntry?> getById(String id) async => _box.get(id);

  @override
  Future<List<JournalEntry>> getAll() async {
    final entries = _box.getAll()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  @override
  Future<List<JournalEntry>> getForDate(String dateKey) async {
    final entries = await getAll();
    return entries.where((entry) => entry.dateKey == dateKey).toList();
  }

  @override
  Future<void> save(JournalEntry entry) => _box.put(entry.id, entry);

  @override
  Future<void> delete(String id) => _box.delete(id);
}
