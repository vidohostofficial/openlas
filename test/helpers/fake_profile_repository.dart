import 'package:fpdart/fpdart.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/profile_repository.dart';
import 'package:openlas/features/profile/domain/timezone_service.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';
import 'package:openlas/features/profile/domain/user_profile.dart';

/// In-memory stand-in for the Supabase profile repository.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.hasGoal = true, UserProfile? profile})
    : profile =
          profile ??
          const UserProfile(
            goal: GoalType.stayFit,
            units: UnitSystem.metric,
            languageCode: 'en',
            timezone: 'UTC',
          );

  /// Whether an active goal exists (= onboarding done).
  bool hasGoal;
  UserProfile profile;

  /// When set, every action fails with this failure.
  Failure? nextFailure;

  final List<UserProfile> saved = <UserProfile>[];
  final List<String> calls = <String>[];

  @override
  Future<AppResult<bool>> hasActiveGoal() async {
    calls.add('hasActiveGoal');
    final failure = nextFailure;
    if (failure != null) return Left<Failure, bool>(failure);
    return Right<Failure, bool>(hasGoal);
  }

  @override
  Future<AppResult<UserProfile>> loadProfile() async {
    calls.add('loadProfile');
    final failure = nextFailure;
    if (failure != null) return Left<Failure, UserProfile>(failure);
    return Right<Failure, UserProfile>(profile);
  }

  @override
  Future<AppResult<Unit>> saveProfile(UserProfile updated) async {
    calls.add('saveProfile');
    final failure = nextFailure;
    if (failure != null) return Left<Failure, Unit>(failure);
    saved.add(updated);
    profile = updated;
    if (updated.goal != null) hasGoal = true;
    return const Right<Failure, Unit>(unit);
  }
}

class FakeTimezoneService implements TimezoneService {
  FakeTimezoneService([this.value = 'Asia/Kolkata']);

  final String? value;

  @override
  Future<String?> detect() async => value;
}
