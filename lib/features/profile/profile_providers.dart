import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/profile/data/device_timezone_service.dart';
import 'package:openlas/features/profile/data/supabase_profile_repository.dart';
import 'package:openlas/features/profile/domain/profile_repository.dart';
import 'package:openlas/features/profile/domain/timezone_service.dart';
import 'package:openlas/features/profile/domain/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Real implementations. Tests replace these with fakes.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return SupabaseProfileRepository(Supabase.instance.client);
});

final timezoneServiceProvider = Provider<TimezoneService>((ref) {
  return const DeviceTimezoneService();
});

/// Loaded each time the Profile screen opens. A failure is returned as DATA
/// (not thrown) so Riverpod does not retry in a loop.
final userProfileProvider = FutureProvider.autoDispose<AppResult<UserProfile>>((
  ref,
) {
  return ref.watch(profileRepositoryProvider).loadProfile();
});

enum OnboardingStatus { needed, done }

/// Onboarding status of ONE user. The router compares [userId] with the
/// signed-in user so a stale answer for another user is never trusted.
class OnboardingState {
  const OnboardingState({required this.userId, required this.status});

  final String? userId;
  final OnboardingStatus status;
}

class OnboardingStateNotifier extends AsyncNotifier<OnboardingState> {
  @override
  Future<OnboardingState> build() async {
    final userId = ref.watch(currentUserProvider.select((v) => v.value?.id));
    if (userId == null) {
      return const OnboardingState(
        userId: null,
        status: OnboardingStatus.done,
      );
    }
    final result = await ref.watch(profileRepositoryProvider).hasActiveGoal();
    // If the check fails (offline etc.) we do not trap the user: they enter
    // the app and the check runs again on the next start.
    final status = result.fold<OnboardingStatus>(
      (failure) => OnboardingStatus.done,
      (hasGoal) => hasGoal ? OnboardingStatus.done : OnboardingStatus.needed,
    );
    return OnboardingState(userId: userId, status: status);
  }

  void markDone(String? userId) {
    state = AsyncData<OnboardingState>(
      OnboardingState(userId: userId, status: OnboardingStatus.done),
    );
  }
}

final onboardingStateProvider =
    AsyncNotifierProvider<OnboardingStateNotifier, OnboardingState>(
      OnboardingStateNotifier.new,
    );
