import 'package:openlas/features/profile/domain/goal_type.dart';
import 'package:openlas/features/profile/domain/unit_system.dart';

/// What onboarding collects and the Profile screen edits.
/// Height and weight are always metric.
class UserProfile {
  const UserProfile({
    required this.units,
    required this.languageCode,
    required this.timezone,
    this.goal,
    this.heightCm,
    this.weightKg,
  });

  final GoalType? goal;
  final double? heightCm;
  final double? weightKg;
  final UnitSystem units;
  final String languageCode;
  final String timezone;
}
