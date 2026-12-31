import '../models/user_preferences.dart';
import '../storage/storage_box.dart';

abstract interface class PreferencesRepository {
  Future<UserPreferences> load();

  Future<void> save(UserPreferences preferences);
}

class HivePreferencesRepository implements PreferencesRepository {
  const HivePreferencesRepository(this._box);

  static const _preferencesKey = 'user_preferences';

  final StorageBox<UserPreferences> _box;

  @override
  Future<UserPreferences> load() async =>
      _box.get(_preferencesKey) ?? const UserPreferences();

  @override
  Future<void> save(UserPreferences preferences) =>
      _box.put(_preferencesKey, preferences);
}
