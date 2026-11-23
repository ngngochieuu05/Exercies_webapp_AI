create table if not exists exercise_rules (
  exercise_id text primary key references exercises(id),
  rule jsonb not null,
  verified boolean default false,
  updated_at timestamptz default now()
);

alter table exercise_rules enable row level security;

drop policy if exists "exercise_rules public read" on exercise_rules;
create policy "exercise_rules public read" on exercise_rules
  for select to anon using (true);
