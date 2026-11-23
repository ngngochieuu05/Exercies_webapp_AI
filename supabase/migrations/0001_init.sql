create extension if not exists pgcrypto;

create table if not exists exercises (
  id text primary key,
  name text not null,
  category text,
  body_part text,
  equipment text,
  muscle_group text,
  target text,
  secondary_muscles jsonb default '[]',
  instructions jsonb default '{}',        -- {en,vi,es,it,tr,ru,zh}
  instruction_steps jsonb default '{}',
  image text,
  gif_url text,
  created_at timestamptz default now()
);

create table if not exists device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id text,
  fcm_token text unique not null,
  platform text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists workout_logs (
  id uuid primary key default gen_random_uuid(),
  user_id text,
  exercise_id text references exercises(id),
  reps int,
  sets int,
  duration_sec int,
  completed_at timestamptz default now()
);

create table if not exists notification_log (
  id uuid primary key default gen_random_uuid(),
  title text,
  body text,
  target text,
  status text,
  error text,
  sent_at timestamptz default now()
);

create index if not exists idx_exercises_category on exercises(category);
create index if not exists idx_exercises_body_part on exercises(body_part);
create index if not exists idx_exercises_equipment on exercises(equipment);
create index if not exists idx_exercises_target on exercises(target);

-- RLS: exercises doc cong khai; cac bang con lai khong co policy => chi service_role (bypass RLS) truy cap duoc
alter table exercises enable row level security;
alter table device_tokens enable row level security;
alter table workout_logs enable row level security;
alter table notification_log enable row level security;

drop policy if exists "exercises public read" on exercises;
create policy "exercises public read" on exercises for select to anon, authenticated using (true);
