import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/features/ai_assistant/presentation/ai_assistant_screen.dart';
import 'package:openlas/features/calendar/presentation/calendar_screen.dart';
import 'package:openlas/features/habits/presentation/habits_screen.dart';
import 'package:openlas/features/home/presentation/home_screen.dart';
import 'package:openlas/features/shell/presentation/shell_scaffold.dart';
import 'package:openlas/features/workout/presentation/workout_screen.dart';

abstract final class AppRoutes {
  static const String home = '/home';
  static const String workout = '/workout';
  static const String habits = '/habits';
  static const String calendar = '/calendar';
  static const String assistant = '/assistant';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.workout,
                builder: (context, state) => const WorkoutScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.habits,
                builder: (context, state) => const HabitsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.assistant,
                builder: (context, state) => const AiAssistantScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
