/// The single main goal chosen in onboarding. [dbValue] must match the
/// `user_goals_goal_type_check` constraint (see supabase/migrations).
enum GoalType {
  loseWeight('lose_weight'),
  buildMuscle('build_muscle'),
  stayFit('stay_fit'),
  buildHabits('build_habits'),
  beProductive('be_productive');

  const GoalType(this.dbValue);

  final String dbValue;

  static GoalType? fromDb(String? value) {
    for (final goal in GoalType.values) {
      if (goal.dbValue == value) return goal;
    }
    return null;
  }
}
