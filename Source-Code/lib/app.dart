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
  ThemeMode _themeMode = ThemeMode.light;
  late final _router = createAppRouter(
    widget.repositories,
    onThemeModeChanged: _setThemeMode,
  );

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final preferences = await widget.repositories.preferences.load();
    if (!mounted) return;
    _setThemeMode(_parseThemeMode(preferences.themeMode));
  }

  void _setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    setState(() {
      _themeMode = mode;
    });
  }

  static ThemeMode _parseThemeMode(String value) => switch (value) {
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => ThemeMode.light,
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Breakfast Habit Streak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      routerConfig: _router,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }
}
