import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode, ValueChanged;

import '../screens/activity_history_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/first_use_setup_screen.dart';
import '../screens/home_screen.dart';
import '../screens/insights_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/launch_screen.dart';
import '../screens/notification_history_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tips_screen.dart';
import '../services/breakfast_habit_service.dart';
import '../storage/app_repositories.dart';
import 'app_navigation_shell.dart';
import 'app_route_names.dart';

GoRouter createAppRouter(
  AppRepositories repositories, {
  ValueChanged<ThemeMode>? onThemeModeChanged,
}) {
  final service = BreakfastHabitService(
    dailyBreakfast: repositories.dailyBreakfast,
    achievements: repositories.achievements,
  );

  return GoRouter(
    initialLocation: '/launch',
    routes: [
      GoRoute(
        path: '/launch',
        name: AppRouteNames.launch,
        builder: (context, state) => LaunchScreen(
          initialize: () async {
            await service.load();
            final preferences = await repositories.preferences.load();
            return preferences.hasCompletedSetup
                ? AppRouteNames.home
                : AppRouteNames.setup;
          },
        ),
      ),
      GoRoute(
        path: '/setup',
        name: AppRouteNames.setup,
        builder: (context, state) =>
            FirstUseSetupScreen(repository: repositories.preferences),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: AppRouteNames.home,
                builder: (context, state) => HomeScreen(
                  service: service,
                  preferencesRepository: repositories.preferences,
                  notificationHistoryRepository:
                      repositories.notificationHistory,
                ),
                routes: [
                  GoRoute(
                    path: 'journal',
                    name: AppRouteNames.journal,
                    builder: (context, state) => JournalScreen(
                      repository: repositories.journal,
                      dailyBreakfastRepository: repositories.dailyBreakfast,
                    ),
                  ),
                  GoRoute(
                    path: 'history',
                    name: AppRouteNames.history,
                    builder: (context, state) => ActivityHistoryScreen(
                      dailyBreakfastRepository: repositories.dailyBreakfast,
                      journalRepository: repositories.journal,
                    ),
                  ),
                  GoRoute(
                    path: 'tips',
                    name: AppRouteNames.tips,
                    builder: (context, state) => const TipsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                name: AppRouteNames.calendar,
                builder: (context, state) => CalendarScreen(service: service),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                name: AppRouteNames.insights,
                builder: (context, state) => InsightsScreen(
                  service: service,
                  achievements: repositories.achievements,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: AppRouteNames.settings,
                builder: (context, state) => SettingsScreen(
                  repository: repositories.preferences,
                  habitService: service,
                  notificationHistoryRepository:
                      repositories.notificationHistory,
                  onThemeModeChanged: onThemeModeChanged,
                ),
                routes: [
                  GoRoute(
                    path: 'notifications',
                    name: AppRouteNames.notificationHistory,
                    builder: (context, state) => NotificationHistoryScreen(
                      repository: repositories.notificationHistory,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
