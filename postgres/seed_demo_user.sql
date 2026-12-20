-- Idempotent demo data for the local user@fitapp.local account.
-- Run with: psql ... -f postgres/seed_demo_user.sql
BEGIN;

WITH target AS (SELECT id FROM app_users WHERE email='user@fitapp.local')
UPDATE user_profiles p
SET display_name='FitAPP Demo User', gender='male', birth_year=2006,
    height_cm=180, weight_kg=65, goal='build_muscle', notifications_enabled=TRUE,
    updated_at=(NOW() AT TIME ZONE 'UTC')
FROM target WHERE p.user_id=target.id;

INSERT INTO user_settings(user_id,weekly_goal_days)
SELECT id,4 FROM app_users WHERE email='user@fitapp.local'
ON CONFLICT (user_id) DO UPDATE SET weekly_goal_days=EXCLUDED.weekly_goal_days,
  updated_at=(NOW() AT TIME ZONE 'UTC');

-- Seven weekly weigh-ins over the last six weeks, ending at today's profile weight.
INSERT INTO body_metrics(user_id,recorded_on,weight_kg,height_cm)
SELECT u.id, CURRENT_DATE - (42 - n*7), 63.8 + n*0.2, 180
FROM app_users u CROSS JOIN generate_series(0,6) AS n
WHERE u.email='user@fitapp.local'
ON CONFLICT (user_id,recorded_on) DO UPDATE
SET weight_kg=EXCLUDED.weight_kg,height_cm=EXCLUDED.height_cm;

-- Two weeks of dashboard values.
INSERT INTO user_home_daily(user_id,day,water_ml,sleep_minutes,heart_rate,calories_burned,water_target_ml,workout_target_minutes)
SELECT u.id, CURRENT_DATE - n,
       1500 + ((n*173 + 415) % 900),
       410 + ((n*31 + 100) % 100),
       62 + ((n*3 + 2) % 15),
       1750 + ((n*97 + 250) % 900), 2200, 45
FROM app_users u CROSS JOIN generate_series(0,13) AS n
WHERE u.email='user@fitapp.local'
ON CONFLICT (user_id,day) DO UPDATE SET
  water_ml=EXCLUDED.water_ml,sleep_minutes=EXCLUDED.sleep_minutes,
  heart_rate=EXCLUDED.heart_rate,calories_burned=EXCLUDED.calories_burned,
  water_target_ml=EXCLUDED.water_target_ml,workout_target_minutes=EXCLUDED.workout_target_minutes,
  updated_at=(NOW() AT TIME ZONE 'UTC');

-- Sleep history for the same two weeks.
INSERT INTO sleep_entries(user_id,date,min)
SELECT u.id,CURRENT_DATE - n,410 + ((n*31 + 100) % 100)
FROM app_users u CROSS JOIN generate_series(0,13) AS n
WHERE u.email='user@fitapp.local'
ON CONFLICT (user_id,date) DO UPDATE SET min=EXCLUDED.min;

-- Three food diary entries per day for the last seven days.
WITH days AS (SELECT CURRENT_DATE - n AS day FROM generate_series(0,6) AS n),
foods_for_demo AS (
  SELECT * FROM (VALUES
    ('breakfast',TIME '07:30',173905::BIGINT,250::NUMERIC,'Yến mạch nấu nước', 'assets/kit/img/oatmeal.png',178,6,4,30),
    ('lunch',TIME '12:15',171477::BIGINT,160::NUMERIC,'Ức gà chín', 'assets/kit/img/chicken.png',264,50,6,0),
    ('dinner',TIME '18:45',169704::BIGINT,180::NUMERIC,'Cơm gạo lứt', 'assets/kit/img/oatmeal.png',221,5,2,46)
  ) AS f(slot,meal_time,food_id,grams,name,image,kcal,protein,fat,carbs)
)
INSERT INTO meal_entries(user_id,id,food_id,grams,name,image,slot,at,kcal,protein,fat,carbs,remind,completed)
SELECT u.id,'demo-'||d.day::TEXT||'-'||f.slot,f.food_id,f.grams,f.name,f.image,f.slot,
       d.day + f.meal_time,f.kcal,f.protein,f.fat,f.carbs,FALSE,TRUE
FROM app_users u CROSS JOIN days d CROSS JOIN foods_for_demo f
WHERE u.email='user@fitapp.local'
ON CONFLICT (user_id,id) DO UPDATE SET
  food_id=EXCLUDED.food_id,grams=EXCLUDED.grams,name=EXCLUDED.name,image=EXCLUDED.image,
  slot=EXCLUDED.slot,at=EXCLUDED.at,kcal=EXCLUDED.kcal,protein=EXCLUDED.protein,
  fat=EXCLUDED.fat,carbs=EXCLUDED.carbs,remind=FALSE,completed=TRUE;

-- Eight completed workouts over the last two weeks.
WITH workout_days AS (
  SELECT * FROM (VALUES
    (13,'0043',3,10,210),(11,'0025',3,10,195),(9,'0259',3,12,180),
    (7,'0043',4,10,240),(5,'0025',4,8,210),(3,'0259',4,12,190),
    (1,'0043',4,12,250),(0,'0025',3,10,200)
  ) AS w(days_ago,exercise_id,sets,reps,duration_sec)
)
INSERT INTO workout_logs(user_id,exercise_id,sets,reps,duration_sec,completed_at)
SELECT u.id,w.exercise_id,w.sets,w.reps,w.duration_sec,
       (CURRENT_DATE-w.days_ago) + TIME '17:30'
FROM app_users u CROSS JOIN workout_days w
WHERE u.email='user@fitapp.local'
  AND NOT EXISTS (
    SELECT 1 FROM workout_logs x WHERE x.user_id=u.id AND x.exercise_id=w.exercise_id
      AND x.completed_at=(CURRENT_DATE-w.days_ago)+TIME '17:30'
  );

-- A sample alarm is present but disabled so it cannot schedule a real notification.
INSERT INTO sleep_alarms(user_id,id,bed_h,bed_m,sleep_min,days,utc_offset_min,vibrate,enabled)
SELECT id,'demo-weekday-sleep',22,30,480,'[1,2,3,4,5]',420,TRUE,FALSE
FROM app_users WHERE email='user@fitapp.local'
ON CONFLICT (user_id,id) DO UPDATE SET
  bed_h=EXCLUDED.bed_h,bed_m=EXCLUDED.bed_m,sleep_min=EXCLUDED.sleep_min,
  days=EXCLUDED.days,utc_offset_min=EXCLUDED.utc_offset_min,
  vibrate=EXCLUDED.vibrate,enabled=FALSE;

COMMIT;
