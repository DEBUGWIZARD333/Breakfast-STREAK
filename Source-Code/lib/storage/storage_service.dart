import 'storage_box.dart';

abstract interface class StorageService {
  Future<void> initialize();

  Future<StorageBox<T>> openBox<T>(String name);

  Future<void> close();
}
