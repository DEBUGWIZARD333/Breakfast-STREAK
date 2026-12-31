abstract interface class StorageBox<T> {
  T? get(String key);

  List<T> getAll();

  Future<void> put(String key, T value);

  Future<void> delete(String key);
}
