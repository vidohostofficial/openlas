-- B3b SQL test. Run in the Supabase SQL Editor AFTER the migration.
-- It creates two throw-away users, checks the constraints, then deletes the
-- users again (their rows go with them: ON DELETE CASCADE).
-- Expected: every row passed = true, last row "ALL CHECKS PASSED" = true.

drop table if exists pg_temp.b3b_results;
create temp table b3b_results (seq serial, check_name text, passed boolean);

delete from auth.users where id in (
  'aaaaaaaa-0000-0000-0000-00000000b3b1',
  'aaaaaaaa-0000-0000-0000-00000000b3b2'
);
insert into auth.users (id, aud, role, email) values
  ('aaaaaaaa-0000-0000-0000-00000000b3b1', 'authenticated', 'authenticated', 'b3b-test-a@example.com'),
  ('aaaaaaaa-0000-0000-0000-00000000b3b2', 'authenticated', 'authenticated', 'b3b-test-b@example.com');

-- the signup trigger created a profile row for each user
insert into b3b_results(check_name, passed)
select 'profile rows created by signup trigger',
       (select count(*) from public.profiles
         where id in ('aaaaaaaa-0000-0000-0000-00000000b3b1',
                      'aaaaaaaa-0000-0000-0000-00000000b3b2')) = 2;

-- goals: all five app values are accepted
do $$
declare g text;
declare ok boolean := true;
begin
  foreach g in array array['lose_weight','build_muscle','stay_fit','build_habits','be_productive'] loop
    begin
      insert into public.user_goals(user_id, goal_type)
      values ('aaaaaaaa-0000-0000-0000-00000000b3b1', g);
      delete from public.user_goals
       where user_id = 'aaaaaaaa-0000-0000-0000-00000000b3b1';
    exception when others then ok := false;
    end;
  end loop;
  insert into b3b_results(check_name, passed) values ('all 5 goal values accepted', ok);
end $$;

-- goals: an unknown value is rejected
do $$
begin
  begin
    insert into public.user_goals(user_id, goal_type)
    values ('aaaaaaaa-0000-0000-0000-00000000b3b1', 'bogus');
    insert into b3b_results(check_name, passed) values ('bogus goal rejected', false);
  exception when check_violation then
    insert into b3b_results(check_name, passed) values ('bogus goal rejected', true);
  end;
end $$;

-- onboarding rule: an ACTIVE goal row means "done"
insert into public.user_goals(user_id, goal_type, is_active)
values ('aaaaaaaa-0000-0000-0000-00000000b3b1', 'stay_fit', true);
insert into b3b_results(check_name, passed)
select 'user A has an active goal (onboarding done)',
       exists(select 1 from public.user_goals
               where user_id = 'aaaaaaaa-0000-0000-0000-00000000b3b1' and is_active);
insert into b3b_results(check_name, passed)
select 'user B has no active goal (onboarding needed)',
       not exists(select 1 from public.user_goals
                   where user_id = 'aaaaaaaa-0000-0000-0000-00000000b3b2' and is_active);

-- units (make sure user A has a preferences row, whatever the trigger does)
insert into public.user_preferences(user_id)
select 'aaaaaaaa-0000-0000-0000-00000000b3b1'
where not exists (select 1 from public.user_preferences
                   where user_id = 'aaaaaaaa-0000-0000-0000-00000000b3b1');

do $$
begin
  begin
    update public.user_preferences set units = 'imperial'
     where user_id = 'aaaaaaaa-0000-0000-0000-00000000b3b1';
    insert into b3b_results(check_name, passed)
    select 'units imperial accepted',
           exists(select 1 from public.user_preferences
                   where user_id = 'aaaaaaaa-0000-0000-0000-00000000b3b1'
                     and units = 'imperial');
  exception when others then
    insert into b3b_results(check_name, passed) values ('units imperial accepted', false);
  end;
  begin
    update public.user_preferences set units = 'stone'
     where user_id = 'aaaaaaaa-0000-0000-0000-00000000b3b1';
    insert into b3b_results(check_name, passed) values ('units stone rejected', false);
  exception when check_violation then
    insert into b3b_results(check_name, passed) values ('units stone rejected', true);
  end;
end $$;

-- height / weight limits (inclusive edges accepted, outside rejected)
do $$
declare v numeric;
declare ok boolean;
begin
  foreach v in array array[50, 250] loop
    begin
      update public.profiles set height_cm = v
       where id = 'aaaaaaaa-0000-0000-0000-00000000b3b1';
      ok := true;
    exception when others then ok := false;
    end;
    insert into b3b_results(check_name, passed) values ('height ' || v || ' accepted', ok);
  end loop;
  foreach v in array array[49, 251] loop
    begin
      update public.profiles set height_cm = v
       where id = 'aaaaaaaa-0000-0000-0000-00000000b3b1';
      ok := false;
    exception when check_violation then ok := true;
    end;
    insert into b3b_results(check_name, passed) values ('height ' || v || ' rejected', ok);
  end loop;
  foreach v in array array[20, 300] loop
    begin
      update public.profiles set weight_kg = v
       where id = 'aaaaaaaa-0000-0000-0000-00000000b3b1';
      ok := true;
    exception when others then ok := false;
    end;
    insert into b3b_results(check_name, passed) values ('weight ' || v || ' accepted', ok);
  end loop;
  foreach v in array array[19, 301] loop
    begin
      update public.profiles set weight_kg = v
       where id = 'aaaaaaaa-0000-0000-0000-00000000b3b1';
      ok := false;
    exception when check_violation then ok := true;
    end;
    insert into b3b_results(check_name, passed) values ('weight ' || v || ' rejected', ok);
  end loop;
end $$;

-- clean up: cascade removes profile / preferences / goals rows
delete from auth.users where id in (
  'aaaaaaaa-0000-0000-0000-00000000b3b1',
  'aaaaaaaa-0000-0000-0000-00000000b3b2'
);
insert into b3b_results(check_name, passed)
select 'test users and their rows removed (cascade)',
       not exists(select 1 from public.profiles
                   where id in ('aaaaaaaa-0000-0000-0000-00000000b3b1',
                                'aaaaaaaa-0000-0000-0000-00000000b3b2'))
       and not exists(select 1 from public.user_goals
                       where user_id in ('aaaaaaaa-0000-0000-0000-00000000b3b1',
                                         'aaaaaaaa-0000-0000-0000-00000000b3b2'));

select check_name, passed from (
  select seq, check_name, passed from b3b_results
  union all
  select 1000000, 'ALL CHECKS PASSED', bool_and(passed) from b3b_results
) t
order by seq;
