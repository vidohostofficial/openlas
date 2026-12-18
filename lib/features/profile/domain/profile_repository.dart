import 'package:fpdart/fpdart.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/features/profile/domain/user_profile.dart';

/// All methods act on the currently signed-in user.
abstract interface class ProfileRepository {
  /// True when the user has an ACTIVE goal row = onboarding is done.
  Future<AppResult<bool>> hasActiveGoal();

  Future<AppResult<UserProfile>> loadProfile();

  /// Saves height/weight (profiles), language/timezone/units
  /// (user_preferences) and, when [UserProfile.goal] is set, the active goal
  /// (user_goals) - the goal is written LAST.
  Future<AppResult<Unit>> saveProfile(UserProfile profile);
}
