-- PostgreSQL 16+ / 18 schema for FitAPP.
-- Timestamps are stored as UTC TIMESTAMP(3) without time zone.

CREATE TABLE IF NOT EXISTS app_users (
  id VARCHAR(64) NOT NULL PRIMARY KEY,
  email VARCHAR(320) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NULL,
  display_name VARCHAR(200) NULL,
  role VARCHAR(16) NOT NULL DEFAULT 'USER' CHECK (role IN ('ADMIN','USER')),
  reset_required BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

ALTER TABLE app_users ADD COLUMN IF NOT EXISTS role VARCHAR(16) NOT NULL DEFAULT 'USER';
ALTER TABLE app_users DROP CONSTRAINT IF EXISTS app_users_role_check;
ALTER TABLE app_users ADD CONSTRAINT app_users_role_check CHECK (role IN ('ADMIN','USER'));

CREATE TABLE IF NOT EXISTS app_sessions (
  token_hash CHAR(64) NOT NULL PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL REFERENCES app_users(id) ON DELETE CASCADE,
  expires_at TIMESTAMP(3) NOT NULL,
  created_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

CREATE TABLE IF NOT EXISTS exercises (
  id VARCHAR(32) NOT NULL PRIMARY KEY,
  name VARCHAR(500) NOT NULL,
  category VARCHAR(150) NULL,
  body_part VARCHAR(150) NULL,
  equipment VARCHAR(150) NULL,
  muscle_group VARCHAR(150) NULL,
  target VARCHAR(150) NULL,
  secondary_muscles TEXT NOT NULL DEFAULT '[]',
  instructions TEXT NOT NULL DEFAULT '{}',
  instruction_steps TEXT NOT NULL DEFAULT '{}',
  image VARCHAR(1000) NULL,
  gif_url VARCHAR(1000) NULL,
  created_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC'),
  CONSTRAINT ck_exercises_secondary_json CHECK (pg_input_is_valid(secondary_muscles, 'json')),
  CONSTRAINT ck_exercises_instructions_json CHECK (pg_input_is_valid(instructions, 'json')),
  CONSTRAINT ck_exercises_steps_json CHECK (pg_input_is_valid(instruction_steps, 'json'))
);

CREATE TABLE IF NOT EXISTS exercise_rules (
  exercise_id VARCHAR(32) NOT NULL PRIMARY KEY REFERENCES exercises(id),
  "rule" TEXT NOT NULL,
  verified BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC'),
  CONSTRAINT ck_exercise_rules_json CHECK (pg_input_is_valid("rule", 'json'))
);

CREATE TABLE IF NOT EXISTS user_profiles (
  user_id VARCHAR(64) NOT NULL PRIMARY KEY,
  display_name VARCHAR(200) NULL,
  gender VARCHAR(40) NULL,
  birth_year INT NULL,
  height_cm DECIMAL(8,2) NULL,
  weight_kg DECIMAL(8,2) NULL,
  goal VARCHAR(80) NULL,
  notifications_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

CREATE TABLE IF NOT EXISTS user_home_daily (
  user_id VARCHAR(64) NOT NULL,
  day DATE NOT NULL,
  water_ml INT NULL CHECK (water_ml BETWEEN 0 AND 20000),
  sleep_minutes INT NULL CHECK (sleep_minutes BETWEEN 0 AND 1440),
  heart_rate INT NULL CHECK (heart_rate BETWEEN 20 AND 250),
  calories_burned INT NULL CHECK (calories_burned BETWEEN 0 AND 20000),
  water_target_ml INT NOT NULL DEFAULT 2000 CHECK (water_target_ml BETWEEN 100 AND 20000),
  workout_target_minutes INT NOT NULL DEFAULT 30 CHECK (workout_target_minutes BETWEEN 1 AND 1440),
  updated_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC'),
  CONSTRAINT pk_user_home_daily PRIMARY KEY (user_id, day)
);

CREATE TABLE IF NOT EXISTS device_tokens (
  id UUID NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id VARCHAR(64) NULL,
  fcm_token VARCHAR(450) NOT NULL UNIQUE,
  platform VARCHAR(40) NULL,
  created_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC'),
  updated_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

CREATE TABLE IF NOT EXISTS workout_logs (
  id UUID NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id VARCHAR(64) NULL,
  exercise_id VARCHAR(32) NULL REFERENCES exercises(id),
  reps INT NOT NULL DEFAULT 0,
  sets INT NOT NULL DEFAULT 0,
  duration_sec INT NOT NULL DEFAULT 0,
  completed_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

CREATE TABLE IF NOT EXISTS notification_log (
  id UUID NOT NULL PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(300) NULL,
  body TEXT NULL,
  target VARCHAR(500) NULL,
  status VARCHAR(40) NULL,
  error TEXT NULL,
  sent_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

CREATE TABLE IF NOT EXISTS foods (
  id BIGINT NOT NULL PRIMARY KEY,
  name_vi VARCHAR(500) NOT NULL,
  name_en VARCHAR(500) NOT NULL,
  image VARCHAR(1000) NOT NULL,
  kcal_100g DECIMAL(10,2) NOT NULL CHECK (kcal_100g >= 0),
  protein_100g DECIMAL(10,2) NOT NULL CHECK (protein_100g >= 0),
  fat_100g DECIMAL(10,2) NOT NULL CHECK (fat_100g >= 0),
  carbs_100g DECIMAL(10,2) NOT NULL CHECK (carbs_100g >= 0),
  source_url VARCHAR(1000) NOT NULL
);

CREATE TABLE IF NOT EXISTS meal_entries (
  user_id VARCHAR(64) NOT NULL,
  id VARCHAR(64) NOT NULL,
  name VARCHAR(500) NOT NULL,
  image VARCHAR(1000) NOT NULL,
  slot VARCHAR(20) NOT NULL CHECK (slot IN ('breakfast','lunch','snack','dinner')),
  at TIMESTAMP(3) NOT NULL,
  kcal INT NOT NULL CHECK (kcal >= 0),
  protein INT NOT NULL CHECK (protein >= 0),
  fat INT NOT NULL CHECK (fat >= 0),
  carbs INT NOT NULL CHECK (carbs >= 0),
  remind BOOLEAN NOT NULL DEFAULT FALSE,
  completed BOOLEAN NOT NULL DEFAULT FALSE,
  food_id BIGINT NULL REFERENCES foods(id),
  grams DECIMAL(10,2) NULL CHECK (grams > 0 AND grams <= 5000),
  CONSTRAINT pk_meal_entries PRIMARY KEY (user_id, id)
);

CREATE TABLE IF NOT EXISTS sleep_alarms (
  user_id VARCHAR(64) NOT NULL,
  id VARCHAR(64) NOT NULL,
  bed_h INT NOT NULL CHECK (bed_h BETWEEN 0 AND 23),
  bed_m INT NOT NULL CHECK (bed_m BETWEEN 0 AND 59),
  sleep_min INT NOT NULL CHECK (sleep_min BETWEEN 1 AND 1439),
  days TEXT NOT NULL DEFAULT '[]' CHECK (pg_input_is_valid(days, 'json')),
  once_date DATE NULL,
  utc_offset_min INT NOT NULL DEFAULT 420 CHECK (utc_offset_min BETWEEN -720 AND 840),
  vibrate BOOLEAN NOT NULL DEFAULT TRUE,
  enabled BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT pk_sleep_alarms PRIMARY KEY (user_id, id)
);

CREATE TABLE IF NOT EXISTS sleep_entries (
  user_id VARCHAR(64) NOT NULL,
  date DATE NOT NULL,
  min INT NOT NULL CHECK (min BETWEEN 1 AND 1439),
  CONSTRAINT pk_sleep_entries PRIMARY KEY (user_id, date)
);

CREATE TABLE IF NOT EXISTS sleep_push_deliveries (
  user_id VARCHAR(64) NOT NULL,
  alarm_id VARCHAR(64) NOT NULL,
  occurrence VARCHAR(40) NOT NULL,
  device_id UUID NOT NULL REFERENCES device_tokens(id) ON DELETE CASCADE,
  sent_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC'),
  CONSTRAINT pk_sleep_push_deliveries PRIMARY KEY (user_id, alarm_id, occurrence, device_id),
  CONSTRAINT fk_sleep_delivery_alarm FOREIGN KEY (user_id, alarm_id)
    REFERENCES sleep_alarms(user_id, id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS body_metrics (
  user_id VARCHAR(64) NOT NULL,
  recorded_on DATE NOT NULL,
  weight_kg DECIMAL(8,2) NOT NULL CHECK (weight_kg BETWEEN 20 AND 400),
  height_cm DECIMAL(8,2) NULL,
  created_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC'),
  CONSTRAINT pk_body_metrics PRIMARY KEY (user_id, recorded_on)
);

CREATE TABLE IF NOT EXISTS user_settings (
  user_id VARCHAR(64) NOT NULL PRIMARY KEY,
  weekly_goal_days INT NOT NULL DEFAULT 3 CHECK (weekly_goal_days BETWEEN 1 AND 7),
  avatar_bytes BYTEA NULL,
  updated_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

CREATE TABLE IF NOT EXISTS progress_photos (
  id VARCHAR(64) NOT NULL PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  taken_at TIMESTAMP(3) NOT NULL,
  angle VARCHAR(10) NOT NULL DEFAULT 'front' CHECK (angle IN ('front','back','left','right')),
  photo_bytes BYTEA NULL,
  weight_kg DECIMAL(8,2) NULL,
  height_cm DECIMAL(8,2) NULL,
  bmi DECIMAL(8,2) NULL,
  body_fat_pct DECIMAL(8,2) NULL,
  created_at TIMESTAMP(3) NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC')
);

CREATE INDEX IF NOT EXISTS ix_exercises_category ON exercises(category);
CREATE INDEX IF NOT EXISTS ix_exercises_body_part ON exercises(body_part);
CREATE INDEX IF NOT EXISTS ix_workout_logs_user_time ON workout_logs(user_id, completed_at DESC);
CREATE INDEX IF NOT EXISTS ix_progress_photos_user_time ON progress_photos(user_id, taken_at DESC);
CREATE INDEX IF NOT EXISTS ix_app_sessions_user ON app_sessions(user_id, expires_at);
