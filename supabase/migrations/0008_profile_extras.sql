-- Ho so: lich su can nang, cai dat (muc tieu tuan, anh dai dien). Chi tai khoan Supabase (khach chi luu tren may).
create table if not exists body_metrics (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  recorded_on date not null,
  weight_kg numeric not null check (weight_kg between 20 and 400),
  height_cm numeric,
  created_at timestamptz default now(),
  primary key (user_id, recorded_on)
);
alter table body_metrics enable row level security;
drop policy if exists body_metrics_own on body_metrics;
create policy body_metrics_own on body_metrics for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create table if not exists user_settings (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  weekly_goal_days int not null default 3 check (weekly_goal_days between 1 and 7),
  avatar_path text,
  updated_at timestamptz default now()
);
alter table user_settings enable row level security;
drop policy if exists user_settings_own on user_settings;
create policy user_settings_own on user_settings for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Bucket rieng tu cho anh dai dien: moi user chi thao tac thu muc <uid>/
insert into storage.buckets (id, name, public) values ('avatars', 'avatars', false) on conflict (id) do nothing;
drop policy if exists avatars_own on storage.objects;
create policy avatars_own on storage.objects for all to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
