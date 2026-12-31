import 'package:go_router/go_router.dart';

import '../screens/calendar_screen.dart';
import '../screens/home_screen.dart';
import '../screens/insights_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tips_screen.dart';
import '../services/breakfast_habit_service.dart';
import 'app_navigation_shell.dart';
import 'app_route_names.dart';

GoRouter createAppRouter(BreakfastHabitService service) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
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
                builder: (context, state) => HomeScreen(service: service),
                routes: [
                  GoRoute(
                    path: 'journal',
                    name: AppRouteNames.journal,
                    builder: (context, state) => const JournalScreen(),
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
                builder: (context, state) => InsightsScreen(service: service),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: AppRouteNames.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
