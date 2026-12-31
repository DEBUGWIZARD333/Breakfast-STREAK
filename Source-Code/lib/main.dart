import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'storage/breakfast_habit_storage.dart';
import 'services/breakfast_habit_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final service = BreakfastHabitService(BreakfastHabitStorage(preferences));
  runApp(BreakfastHabitApp(service: service));
}
