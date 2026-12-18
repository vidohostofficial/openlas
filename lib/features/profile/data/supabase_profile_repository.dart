import 'package:fpdart/fpdart.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/core/errors/failures.dart';
import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/profile_repository.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';
import 'package:openlas/features/profile/domain/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;

/// Tables used (columns verified against the live DB, see startingprompt
/// section 6B): profiles, user_preferences, user_goals. RLS limits every
/// query to the signed-in user.
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final supa.SupabaseClient _client;

  Future<AppResult<T>> _run<T>(Future<T> Function(String userId) action) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      return Left<Failure, T>(const AuthFailure('Not signed in'));
    }
    try {
      return Right<Failure, T>(await action(userId));
    } on supa.PostgrestException catch (error) {
      return Left<Failure, T>(UnknownFailure(error.message));
    } catch (error) {
      return Left<Failure, T>(UnknownFailure(error.toString()));
    }
  }

  Future<List<Map<String, dynamic>>> _activeGoals(
    String userId,
    String columns,
  ) {
    return _client
        .from('user_goals')
        .select(columns)
        .eq('user_id', userId)
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .limit(1);
  }

  @override
  Future<AppResult<bool>> hasActiveGoal() {
    return _run<bool>((userId) async {
      final rows = await _activeGoals(userId, 'id');
      return rows.isNotEmpty;
    });
  }

  @override
  Future<AppResult<UserProfile>> loadProfile() {
    return _run<UserProfile>((userId) async {
      final profileRow = await _client
          .from('profiles')
          .select('height_cm, weight_kg')
          .eq('id', userId)
          .maybeSingle();
      final prefsRow = await _client
          .from('user_preferences')
          .select('language_code, timezone, units')
          .eq('user_id', userId)
          .maybeSingle();
      final goals = await _activeGoals(userId, 'goal_type');

      return UserProfile(
        goal: goals.isEmpty
            ? null
            : GoalType.fromDb(goals.first['goal_type'] as String?),
        heightCm: (profileRow?['height_cm'] as num?)?.toDouble(),
        weightKg: (profileRow?['weight_kg'] as num?)?.toDouble(),
        units: UnitSystem.fromDb(prefsRow?['units'] as String?),
        languageCode: (prefsRow?['language_code'] as String?) ?? 'en',
        timezone: (prefsRow?['timezone'] as String?) ?? 'UTC',
      );
    });
  }

  @override
  Future<AppResult<Unit>> saveProfile(UserProfile profile) {
    return _run<Unit>((userId) async {
      await _saveBody(userId, profile);
      await _savePreferences(userId, profile);
      final goal = profile.goal;
      if (goal != null) await _saveGoal(userId, goal);
      return unit;
    });
  }

  Future<void> _saveBody(String userId, UserProfile profile) async {
    final body = <String, Object?>{
      'height_cm': profile.heightCm,
      'weight_kg': profile.weightKg,
    };
    final updated = await _client
        .from('profiles')
        .update(body)
        .eq('id', userId)
        .select('id');
    if (updated.isEmpty) {
      await _client.from('profiles').insert(<String, Object?>{
        'id': userId,
        ...body,
      });
    }
  }

  Future<void> _savePreferences(String userId, UserProfile profile) async {
    final prefs = <String, Object?>{
      'language_code': profile.languageCode,
      'timezone': profile.timezone,
      'units': profile.units.dbValue,
    };
    final updated = await _client
        .from('user_preferences')
        .update(prefs)
        .eq('user_id', userId)
        .select('user_id');
    if (updated.isEmpty) {
      await _client.from('user_preferences').insert(<String, Object?>{
        'user_id': userId,
        ...prefs,
      });
    }
  }

  Future<void> _saveGoal(String userId, GoalType goal) async {
    final existing = await _activeGoals(userId, 'id');
    if (existing.isNotEmpty) {
      await _client
          .from('user_goals')
          .update(<String, Object?>{'goal_type': goal.dbValue})
          .eq('id', existing.first['id'] as String);
    } else {
      await _client.from('user_goals').insert(<String, Object?>{
        'user_id': userId,
        'goal_type': goal.dbValue,
        'is_active': true,
      });
    }
  }
}
