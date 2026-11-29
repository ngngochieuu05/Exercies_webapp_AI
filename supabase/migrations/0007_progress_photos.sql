-- Progress photos: metadata table + private storage bucket.
-- Client talks to Supabase directly with the signed-in user's JWT; guests keep photos on device only.
create table if not exists progress_photos (
  id uuid primary key,
  user_id text not null,
  taken_at timestamptz not null,
  angle text not null default 'front' check (angle in ('front','back','left','right')),
  storage_path text not null,
  weight_kg numeric check (weight_kg is null or weight_kg between 20 and 400),
  height_cm numeric check (height_cm is null or height_cm between 50 and 250),
  bmi numeric,
  body_fat_pct numeric check (body_fat_pct is null or body_fat_pct between 1 and 70),
  created_at timestamptz not null default now()
);
create index if not exists progress_photos_user_taken on progress_photos (user_id, taken_at desc);

alter table progress_photos enable row level security;
drop policy if exists progress_photos_select on progress_photos;
drop policy if exists progress_photos_insert on progress_photos;
drop policy if exists progress_photos_update on progress_photos;
drop policy if exists progress_photos_delete on progress_photos;
create policy progress_photos_select on progress_photos for select to authenticated using (user_id = auth.uid()::text);
create policy progress_photos_insert on progress_photos for insert to authenticated with check (user_id = auth.uid()::text);
create policy progress_photos_update on progress_photos for update to authenticated using (user_id = auth.uid()::text) with check (user_id = auth.uid()::text);
create policy progress_photos_delete on progress_photos for delete to authenticated using (user_id = auth.uid()::text);

-- Private bucket; objects live under "<user id>/<photo id>.jpg".
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('progress-photos', 'progress-photos', false, 10485760, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

drop policy if exists progress_photos_obj_select on storage.objects;
drop policy if exists progress_photos_obj_insert on storage.objects;
drop policy if exists progress_photos_obj_update on storage.objects;
drop policy if exists progress_photos_obj_delete on storage.objects;
create policy progress_photos_obj_select on storage.objects for select to authenticated
  using (bucket_id = 'progress-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy progress_photos_obj_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'progress-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy progress_photos_obj_update on storage.objects for update to authenticated
  using (bucket_id = 'progress-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy progress_photos_obj_delete on storage.objects for delete to authenticated
  using (bucket_id = 'progress-photos' and (storage.foldername(name))[1] = auth.uid()::text);
