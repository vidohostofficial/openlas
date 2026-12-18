import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:openlas/features/ai_assistant/presentation/ai_assistant_screen.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/auth/presentation/forgot_password_screen.dart';
import 'package:openlas/features/auth/presentation/login_screen.dart';
import 'package:openlas/features/auth/presentation/sign_up_screen.dart';
import 'package:openlas/features/auth/presentation/upgrade_screen.dart';
import 'package:openlas/features/calendar/presentation/calendar_screen.dart';
import 'package:openlas/features/habits/presentation/habits_screen.dart';
import 'package:openlas/features/home/presentation/home_screen.dart';
import 'package:openlas/features/profile/presentation/onboarding_screen.dart';
import 'package:openlas/features/profile/presentation/profile_screen.dart';
import 'package:openlas/features/profile/presentation/startup_loading_screen.dart';
import 'package:openlas/features/profile/profile_providers.dart';
import 'package:openlas/features/shell/presentation/shell_scaffold.dart';
import 'package:openlas/features/workout/presentation/workout_screen.dart';

abstract final class AppRoutes {
  static const String home = '/home';
  static const String workout = '/workout';
  static const String habits = '/habits';
  static const String calendar = '/calendar';
  static const String assistant = '/assistant';

  static const String login = '/auth/login';
  static const String signUp = '/auth/signup';
  static const String forgotPassword = '/auth/forgot';
  static const String upgrade = '/upgrade';

  static const String onboarding = '/onboarding';
  static const String profile = '/profile';
  static const String loading = '/loading';
}

/// Tells the router to re-check redirects whenever the auth state changes.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  /// Re-run the redirect (used when the onboarding status changes).
  void ping() => notifyListeners();

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final refresh = _AuthRefreshNotifier(repository.authStateChanges());
  ref.onDispose(refresh.dispose);
  ref.listen(onboardingStateProvider, (previous, next) => refresh.ping());

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = repository.currentUser;
      final location = state.matchedLocation;
      final isAuthRoute = location.startsWith('/auth');

      if (user == null) return isAuthRoute ? null : AppRoutes.login;

      // Signed in: wait until we know THIS user's onboarding status.
      final onboarding = ref.read(onboardingStateProvider);
      final known = onboarding.value;
      if (known == null || known.userId != user.id || onboarding.isLoading) {
        return location == AppRoutes.loading ? null : AppRoutes.loading;
      }

      if (known.status == OnboardingStatus.needed) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      final isSetupRoute =
          location == AppRoutes.loading || location == AppRoutes.onboarding;
      if (isAuthRoute || isSetupRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.upgrade,
        builder: (context, state) => const UpgradeScreen(),
      ),
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const StartupLoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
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
