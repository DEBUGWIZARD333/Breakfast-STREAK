import '../models/notification_log_entry.dart';
import '../storage/storage_box.dart';

abstract interface class NotificationHistoryRepository {
  Future<List<NotificationLogEntry>> getAll();

  Future<bool> exists(String id);

  Future<void> record(NotificationLogEntry entry);

  Future<void> clear();
}

class HiveNotificationHistoryRepository
    implements NotificationHistoryRepository {
  const HiveNotificationHistoryRepository(this._box);

  final StorageBox<NotificationLogEntry> _box;

  @override
  Future<List<NotificationLogEntry>> getAll() async {
    final entries = _box.getAll()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  @override
  Future<bool> exists(String id) async => _box.get(id) != null;

  @override
  Future<void> record(NotificationLogEntry entry) => _box.put(entry.id, entry);

  @override
  Future<void> clear() async {
    final entries = _box.getAll();
    for (final entry in entries) {
      await _box.delete(entry.id);
    }
  }
}
