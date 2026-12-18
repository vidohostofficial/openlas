-- B3b: align four CHECK constraints with the values the app uses.
-- Idempotent: safe to run more than once.
-- Run BEFORE installing the B3b app build (the app writes these values).
--
-- NOT VALID = new and updated rows are always checked; rows that already
-- exist are not re-scanned (there should be none that conflict).

-- 1) Main goal: the five goals offered in onboarding.
alter table public.user_goals
  drop constraint if exists user_goals_goal_type_check;
alter table public.user_goals
  add constraint user_goals_goal_type_check
  check (goal_type in (
    'lose_weight', 'build_muscle', 'stay_fit', 'build_habits', 'be_productive'
  )) not valid;

-- 2) Display units.
alter table public.user_preferences
  drop constraint if exists user_preferences_units_check;
alter table public.user_preferences
  add constraint user_preferences_units_check
  check (units in ('metric', 'imperial')) not valid;

-- 3) Height in cm (same range as the app validator).
alter table public.profiles
  drop constraint if exists profiles_height_cm_check;
alter table public.profiles
  add constraint profiles_height_cm_check
  check (height_cm is null or (height_cm >= 50 and height_cm <= 250)) not valid;

-- 4) Weight in kg (same range as the app validator).
alter table public.profiles
  drop constraint if exists profiles_weight_kg_check;
alter table public.profiles
  add constraint profiles_weight_kg_check
  check (weight_kg is null or (weight_kg >= 20 and weight_kg <= 300)) not valid;
