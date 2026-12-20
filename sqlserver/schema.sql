-- SQL Server 2019+. Run in the FinApp database with a database owner account.
-- Timestamps are UTC DATETIME2. Only the Java API account should access these tables.
IF OBJECT_ID(N'dbo.app_users', N'U') IS NULL
CREATE TABLE dbo.app_users (
  id NVARCHAR(64) NOT NULL PRIMARY KEY,
  email NVARCHAR(320) NOT NULL UNIQUE,
  password_hash NVARCHAR(255) NULL,
  display_name NVARCHAR(200) NULL,
  reset_required BIT NOT NULL DEFAULT 0,
  created_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID(N'dbo.app_sessions', N'U') IS NULL
CREATE TABLE dbo.app_sessions (
  token_hash CHAR(64) NOT NULL PRIMARY KEY,
  user_id NVARCHAR(64) NOT NULL REFERENCES dbo.app_users(id) ON DELETE CASCADE,
  expires_at DATETIME2(3) NOT NULL,
  created_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID(N'dbo.exercises', N'U') IS NULL
CREATE TABLE dbo.exercises (
  id NVARCHAR(32) NOT NULL PRIMARY KEY,
  name NVARCHAR(500) NOT NULL,
  category NVARCHAR(150) NULL,
  body_part NVARCHAR(150) NULL,
  equipment NVARCHAR(150) NULL,
  muscle_group NVARCHAR(150) NULL,
  target NVARCHAR(150) NULL,
  secondary_muscles NVARCHAR(MAX) NOT NULL DEFAULT N'[]',
  instructions NVARCHAR(MAX) NOT NULL DEFAULT N'{}',
  instruction_steps NVARCHAR(MAX) NOT NULL DEFAULT N'{}',
  image NVARCHAR(1000) NULL,
  gif_url NVARCHAR(1000) NULL,
  created_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
  CONSTRAINT CK_exercises_secondary_json CHECK (ISJSON(secondary_muscles) = 1),
  CONSTRAINT CK_exercises_instructions_json CHECK (ISJSON(instructions) = 1),
  CONSTRAINT CK_exercises_steps_json CHECK (ISJSON(instruction_steps) = 1)
);
IF OBJECT_ID(N'dbo.exercise_rules', N'U') IS NULL
CREATE TABLE dbo.exercise_rules (
  exercise_id NVARCHAR(32) NOT NULL PRIMARY KEY REFERENCES dbo.exercises(id),
  [rule] NVARCHAR(MAX) NOT NULL,
  verified BIT NOT NULL DEFAULT 0,
  updated_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
  CONSTRAINT CK_exercise_rules_json CHECK (ISJSON([rule]) = 1)
);
IF OBJECT_ID(N'dbo.user_profiles', N'U') IS NULL
CREATE TABLE dbo.user_profiles (
  user_id NVARCHAR(64) NOT NULL PRIMARY KEY,
  display_name NVARCHAR(200) NULL,
  gender NVARCHAR(40) NULL,
  birth_year INT NULL,
  height_cm DECIMAL(8,2) NULL,
  weight_kg DECIMAL(8,2) NULL,
  goal NVARCHAR(80) NULL,
  notifications_enabled BIT NOT NULL DEFAULT 1,
  updated_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID(N'dbo.user_home_daily', N'U') IS NULL
CREATE TABLE dbo.user_home_daily (
  user_id NVARCHAR(64) NOT NULL,
  day DATE NOT NULL,
  water_ml INT NULL CHECK (water_ml BETWEEN 0 AND 20000),
  sleep_minutes INT NULL CHECK (sleep_minutes BETWEEN 0 AND 1440),
  heart_rate INT NULL CHECK (heart_rate BETWEEN 20 AND 250),
  calories_burned INT NULL CHECK (calories_burned BETWEEN 0 AND 20000),
  water_target_ml INT NOT NULL DEFAULT 2000 CHECK (water_target_ml BETWEEN 100 AND 20000),
  workout_target_minutes INT NOT NULL DEFAULT 30 CHECK (workout_target_minutes BETWEEN 1 AND 1440),
  updated_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
  CONSTRAINT PK_user_home_daily PRIMARY KEY (user_id, day)
);
IF OBJECT_ID(N'dbo.device_tokens', N'U') IS NULL
CREATE TABLE dbo.device_tokens (
  id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(),
  user_id NVARCHAR(64) NULL,
  fcm_token NVARCHAR(450) NOT NULL UNIQUE,
  platform NVARCHAR(40) NULL,
  created_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
  updated_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID(N'dbo.workout_logs', N'U') IS NULL
CREATE TABLE dbo.workout_logs (
  id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(),
  user_id NVARCHAR(64) NULL,
  exercise_id NVARCHAR(32) NULL REFERENCES dbo.exercises(id),
  reps INT NOT NULL DEFAULT 0,
  sets INT NOT NULL DEFAULT 0,
  duration_sec INT NOT NULL DEFAULT 0,
  completed_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID(N'dbo.notification_log', N'U') IS NULL
CREATE TABLE dbo.notification_log (
  id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(),
  title NVARCHAR(300) NULL,
  body NVARCHAR(MAX) NULL,
  target NVARCHAR(500) NULL,
  status NVARCHAR(40) NULL,
  error NVARCHAR(MAX) NULL,
  sent_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID(N'dbo.foods', N'U') IS NULL
CREATE TABLE dbo.foods (
  id BIGINT NOT NULL PRIMARY KEY,
  name_vi NVARCHAR(500) NOT NULL,
  name_en NVARCHAR(500) NOT NULL,
  image NVARCHAR(1000) NOT NULL,
  kcal_100g DECIMAL(10,2) NOT NULL CHECK (kcal_100g >= 0),
  protein_100g DECIMAL(10,2) NOT NULL CHECK (protein_100g >= 0),
  fat_100g DECIMAL(10,2) NOT NULL CHECK (fat_100g >= 0),
  carbs_100g DECIMAL(10,2) NOT NULL CHECK (carbs_100g >= 0),
  source_url NVARCHAR(1000) NOT NULL
);
IF OBJECT_ID(N'dbo.meal_entries', N'U') IS NULL
CREATE TABLE dbo.meal_entries (
  user_id NVARCHAR(64) NOT NULL,
  id NVARCHAR(64) NOT NULL,
  name NVARCHAR(500) NOT NULL,
  image NVARCHAR(1000) NOT NULL,
  slot NVARCHAR(20) NOT NULL CHECK (slot IN (N'breakfast',N'lunch',N'snack',N'dinner')),
  at DATETIME2(3) NOT NULL,
  kcal INT NOT NULL CHECK (kcal >= 0),
  protein INT NOT NULL CHECK (protein >= 0),
  fat INT NOT NULL CHECK (fat >= 0),
  carbs INT NOT NULL CHECK (carbs >= 0),
  remind BIT NOT NULL DEFAULT 0,
  completed BIT NOT NULL DEFAULT 0,
  food_id BIGINT NULL REFERENCES dbo.foods(id),
  grams DECIMAL(10,2) NULL CHECK (grams > 0 AND grams <= 5000),
  CONSTRAINT PK_meal_entries PRIMARY KEY (user_id,id)
);
IF COL_LENGTH(N'dbo.meal_entries', N'completed') IS NULL
ALTER TABLE dbo.meal_entries ADD completed BIT NOT NULL CONSTRAINT DF_meal_entries_completed DEFAULT 0;
IF OBJECT_ID(N'dbo.sleep_alarms', N'U') IS NULL
CREATE TABLE dbo.sleep_alarms (
  user_id NVARCHAR(64) NOT NULL,
  id NVARCHAR(64) NOT NULL,
  bed_h INT NOT NULL CHECK (bed_h BETWEEN 0 AND 23),
  bed_m INT NOT NULL CHECK (bed_m BETWEEN 0 AND 59),
  sleep_min INT NOT NULL CHECK (sleep_min BETWEEN 1 AND 1439),
  days NVARCHAR(40) NOT NULL DEFAULT N'[]' CHECK (ISJSON(days) = 1),
  once_date DATE NULL,
  utc_offset_min INT NOT NULL DEFAULT 420 CHECK (utc_offset_min BETWEEN -720 AND 840),
  vibrate BIT NOT NULL DEFAULT 1,
  enabled BIT NOT NULL DEFAULT 1,
  CONSTRAINT PK_sleep_alarms PRIMARY KEY (user_id,id)
);
IF OBJECT_ID(N'dbo.sleep_entries', N'U') IS NULL
CREATE TABLE dbo.sleep_entries (
  user_id NVARCHAR(64) NOT NULL,
  [date] DATE NOT NULL,
  [min] INT NOT NULL CHECK ([min] BETWEEN 1 AND 1439),
  CONSTRAINT PK_sleep_entries PRIMARY KEY (user_id,[date])
);
IF OBJECT_ID(N'dbo.sleep_push_deliveries', N'U') IS NULL
CREATE TABLE dbo.sleep_push_deliveries (
  user_id NVARCHAR(64) NOT NULL,
  alarm_id NVARCHAR(64) NOT NULL,
  occurrence NVARCHAR(40) NOT NULL,
  device_id UNIQUEIDENTIFIER NOT NULL REFERENCES dbo.device_tokens(id) ON DELETE CASCADE,
  sent_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
  CONSTRAINT PK_sleep_push_deliveries PRIMARY KEY (user_id,alarm_id,occurrence,device_id),
  CONSTRAINT FK_sleep_delivery_alarm FOREIGN KEY (user_id,alarm_id)
    REFERENCES dbo.sleep_alarms(user_id,id) ON DELETE CASCADE
);
IF OBJECT_ID(N'dbo.body_metrics', N'U') IS NULL
CREATE TABLE dbo.body_metrics (
  user_id NVARCHAR(64) NOT NULL,
  recorded_on DATE NOT NULL,
  weight_kg DECIMAL(8,2) NOT NULL CHECK (weight_kg BETWEEN 20 AND 400),
  height_cm DECIMAL(8,2) NULL,
  created_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME(),
  CONSTRAINT PK_body_metrics PRIMARY KEY (user_id,recorded_on)
);
IF OBJECT_ID(N'dbo.user_settings', N'U') IS NULL
CREATE TABLE dbo.user_settings (
  user_id NVARCHAR(64) NOT NULL PRIMARY KEY,
  weekly_goal_days INT NOT NULL DEFAULT 3 CHECK (weekly_goal_days BETWEEN 1 AND 7),
  avatar_bytes VARBINARY(MAX) NULL,
  updated_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
IF OBJECT_ID(N'dbo.progress_photos', N'U') IS NULL
CREATE TABLE dbo.progress_photos (
  id NVARCHAR(64) NOT NULL PRIMARY KEY,
  user_id NVARCHAR(64) NOT NULL,
  taken_at DATETIME2(3) NOT NULL,
  angle NVARCHAR(10) NOT NULL DEFAULT N'front' CHECK (angle IN (N'front',N'back',N'left',N'right')),
  photo_bytes VARBINARY(MAX) NULL,
  weight_kg DECIMAL(8,2) NULL,
  height_cm DECIMAL(8,2) NULL,
  bmi DECIMAL(8,2) NULL,
  body_fat_pct DECIMAL(8,2) NULL,
  created_at DATETIME2(3) NOT NULL DEFAULT SYSUTCDATETIME()
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_exercises_category' AND object_id = OBJECT_ID(N'dbo.exercises'))
CREATE INDEX IX_exercises_category ON dbo.exercises(category);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_exercises_body_part' AND object_id = OBJECT_ID(N'dbo.exercises'))
CREATE INDEX IX_exercises_body_part ON dbo.exercises(body_part);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_workout_logs_user_time' AND object_id = OBJECT_ID(N'dbo.workout_logs'))
CREATE INDEX IX_workout_logs_user_time ON dbo.workout_logs(user_id,completed_at DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_progress_photos_user_time' AND object_id = OBJECT_ID(N'dbo.progress_photos'))
CREATE INDEX IX_progress_photos_user_time ON dbo.progress_photos(user_id,taken_at DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_app_sessions_user' AND object_id = OBJECT_ID(N'dbo.app_sessions'))
CREATE INDEX IX_app_sessions_user ON dbo.app_sessions(user_id,expires_at);
