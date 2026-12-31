import 'package:hive_ce/hive.dart';

import 'storage_box.dart';

class HiveStorageBox<T> implements StorageBox<T> {
  const HiveStorageBox(this._box);

  final Box<T> _box;

  @override
  T? get(String key) => _box.get(key);

  @override
  List<T> getAll() => _box.values.toList(growable: false);

  @override
  Future<void> put(String key, T value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);
}
