# B3b - Onboarding and Profile (design + plan)

Status: written, NOT yet verified (no Flutter in the authoring sandbox;
verification = GitHub Actions + phone test).

## Decisions (all recorded in startingprompt.txt section 13)
- Short onboarding, 3 steps: goal (required) / height, weight, units
  (skippable) / language + time zone (prefilled, skippable).
- One main goal from 5: lose_weight, build_muscle, stay_fit, build_habits,
  be_productive. Changeable later in Profile.
- "Onboarding done" = an ACTIVE row in user_goals. No new flag column.
- Data stored metric (cm, kg). Imperial is display only (ft+in, lb).
- Ranges: height 50-250 cm, weight 20-300 kg (also enforced in the DB).
- Time zone auto-detected (flutter_timezone ^5.0.1, `.identifier`), changeable
  from a list of common zones.
- Language: the existing language button changes the UI at once; the current
  language is stored in user_preferences.language_code on save.
- One Profile screen from the account menu: goal, units, height, weight,
  language, time zone, Save, Sign out, Delete account (placeholder until B3d).
- If the onboarding check fails (offline) the user is NOT blocked.

## Data flow
- Save order: profiles (height/weight) -> user_preferences (language, tz,
  units) -> user_goals (LAST, it is the "done" marker). Update the existing
  row; insert only when no row exists (uniqueness of user_id is unknown).
- Router: signed in + status unknown/other user -> /loading; needed ->
  /onboarding; done -> Home. Status lives in onboardingStateProvider
  (AsyncNotifier, keyed by user id), refreshed on user change.

## Files
New: lib/features/profile/** , supabase/migrations/20261217_b3b_constraints.sql,
supabase/tests/b3b_constraints_test.sql, tests in test/features/profile/**,
test/helpers/{fake_profile_repository,test_app}.dart.
Changed: pubspec.yaml, app_router.dart, app_localizations.dart (38 keys en+hi),
account_menu_button.dart (Profile item + shared sign-out), widget_test.dart,
login_flow_test.dart (use buildTestApp).

## Known gaps (on purpose)
- A saved language is not re-applied automatically on a fresh install/device
  (needs the locale provider; planned with settings work).
- Delete account is a placeholder until B3d.
- Units toggle converts typed values; sub-0.1 rounding is expected.
