import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/features/auth/auth_providers.dart';
import 'package:openlas/features/profile/domain/profile_repository.dart';
import 'package:openlas/features/profile/domain/user_profile.dart';
import 'package:openlas/features/profile/profile_providers.dart';

class ProfileActionState {
  const ProfileActionState({this.isLoading = false, this.failure});

  final bool isLoading;
  final Failure? failure;
}

/// Saves the profile / finishes onboarding and exposes loading + error state.
class ProfileController extends Notifier<ProfileActionState> {
  @override
  ProfileActionState build() => const ProfileActionState();

  ProfileRepository get _repository => ref.read(profileRepositoryProvider);

  void clearError() {
    if (state.failure != null || state.isLoading) {
      state = const ProfileActionState();
    }
  }

  Future<bool> save(UserProfile profile) async {
    state = const ProfileActionState(isLoading: true);
    final result = await _repository.saveProfile(profile);
    return result.fold<bool>(
      (failure) {
        state = ProfileActionState(failure: failure);
        return false;
      },
      (_) {
        state = const ProfileActionState();
        return true;
      },
    );
  }

  Future<bool> completeOnboarding(UserProfile profile) async {
    final saved = await save(profile);
    if (saved) {
      final userId = ref.read(authRepositoryProvider).currentUser?.id;
      ref.read(onboardingStateProvider.notifier).markDone(userId);
    }
    return saved;
  }
}

final profileControllerProvider =
    NotifierProvider<ProfileController, ProfileActionState>(
      ProfileController.new,
    );
