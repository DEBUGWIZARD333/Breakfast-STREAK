import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'screens/home_screen.dart';
import 'services/breakfast_habit_service.dart';

class BreakfastHabitApp extends StatelessWidget {
  const BreakfastHabitApp({super.key, required this.service});

  final BreakfastHabitService service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Breakfast Habit Streak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: HomeScreen(service: service),
    );
  }
}
