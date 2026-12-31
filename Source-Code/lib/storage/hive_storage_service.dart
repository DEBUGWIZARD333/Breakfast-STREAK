import 'package:hive_ce_flutter/hive_flutter.dart';

import 'hive_adapters.dart';
import 'hive_storage_box.dart';
import 'storage_box.dart';
import 'storage_service.dart';

class HiveStorageService implements StorageService {
  HiveStorageService({this.directory});

  final String? directory;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    if (directory == null) {
      await Hive.initFlutter();
    } else {
      Hive.init(directory!);
    }

    _registerAdapters();
    _initialized = true;
  }

  @override
  Future<StorageBox<T>> openBox<T>(String name) async {
    if (!_initialized) {
      throw StateError('Initialize local storage before opening a box.');
    }
    return HiveStorageBox<T>(await Hive.openBox<T>(name));
  }

  @override
  Future<void> close() async {
    if (!_initialized) return;
    await Hive.close();
    _initialized = false;
  }

  void _registerAdapters() {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(DailyBreakfastRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(JournalEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(UserPreferencesAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(AchievementAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(NotificationLogAdapter());
    }
  }
}
