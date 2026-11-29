-- Daily measurements entered by the user, not generated sensor values.
create table if not exists user_home_daily (
  user_id text not null,
  day date not null,
  water_ml integer check (water_ml between 0 and 20000),
  sleep_minutes integer check (sleep_minutes between 0 and 1440),
  heart_rate integer check (heart_rate between 20 and 250),
  calories_burned integer check (calories_burned between 0 and 20000),
  water_target_ml integer not null default 2000 check (water_target_ml between 100 and 20000),
  workout_target_minutes integer not null default 30 check (workout_target_minutes between 1 and 1440),
  updated_at timestamptz not null default now(),
  primary key (user_id, day)
);
-- Access only through the backend, which verifies the Supabase Bearer token.
alter table user_home_daily enable row level security;
