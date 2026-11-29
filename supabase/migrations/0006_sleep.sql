create table if not exists public.sleep_alarms (
 user_id uuid not null references auth.users(id) on delete cascade,
 id text not null,
 bed_h int not null check (bed_h between 0 and 23),
 bed_m int not null check (bed_m between 0 and 59),
 sleep_min int not null check (sleep_min between 1 and 1439),
 days int[] not null default '{}' check (days <@ array[1,2,3,4,5,6,7]),
 once_date date,
 utc_offset_min int not null default 420 check (utc_offset_min between -720 and 840),
 vibrate boolean not null default true,
 enabled boolean not null default true,
 primary key(user_id,id)
);
create table if not exists public.sleep_entries (
 user_id uuid not null references auth.users(id) on delete cascade,
 date date not null,
 min int not null check (min between 1 and 1439),
 primary key(user_id,date)
);
create table if not exists public.sleep_push_deliveries (
 user_id uuid not null,
 alarm_id text not null,
 occurrence text not null,
 device_id uuid not null references device_tokens(id) on delete cascade,
 sent_at timestamptz not null default now(),
 primary key(user_id,alarm_id,occurrence,device_id),
 foreign key(user_id,alarm_id) references sleep_alarms(user_id,id) on delete cascade
);
alter table public.sleep_alarms enable row level security;
alter table public.sleep_entries enable row level security;
alter table public.sleep_push_deliveries enable row level security;
drop policy if exists sleep_alarms_owner on public.sleep_alarms;
create policy sleep_alarms_owner on public.sleep_alarms for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists sleep_entries_owner on public.sleep_entries;
create policy sleep_entries_owner on public.sleep_entries for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
grant select,insert,update,delete on public.sleep_alarms, public.sleep_entries to authenticated;
