create table if not exists user_profiles (
  user_id text primary key,
  display_name text,
  gender text,
  birth_year int,
  height_cm numeric,
  weight_kg numeric,
  goal text,
  notifications_enabled boolean not null default true,
  updated_at timestamptz default now()
);

-- RLS: khong co policy => chi service_role / DB role cua backend truy cap duoc
alter table user_profiles enable row level security;
