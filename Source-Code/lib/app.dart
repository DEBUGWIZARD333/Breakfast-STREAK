import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'navigation/app_router.dart';
import 'storage/app_repositories.dart';

class BreakfastHabitApp extends StatefulWidget {
  const BreakfastHabitApp({super.key, required this.repositories});

  final AppRepositories repositories;

  @override
  State<BreakfastHabitApp> createState() => _BreakfastHabitAppState();
}

class _BreakfastHabitAppState extends State<BreakfastHabitApp> {
  late final _router = createAppRouter(widget.repositories);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Breakfast Habit Streak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }
}
