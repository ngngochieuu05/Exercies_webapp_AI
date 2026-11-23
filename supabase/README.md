# Supabase

## 1. Tao project
1. Vao https://supabase.com -> New project (chon region gan, dat Database Password va luu lai).
2. Doi project khoi tao xong.

## 2. Chay migration
- Cach A (SQL Editor): mo `migrations/0001_init.sql`, dan vao SQL Editor, Run.
- Cach B (CLI): `supabase login`, `supabase link --project-ref <ref>`, `supabase db push` (chay tu thu muc `supabase/..`).

## 3. Import seed (1324 bai tap)
Seed chia 3 file `seed_01.sql` ... `seed_03.sql` (~4MB moi file). Chay theo thu tu.
- Khuyen dung psql (SQL Editor co the nghen voi file 4MB):
  `psql "<connection string>" -f seed_01.sql -f seed_02.sql -f seed_03.sql`
- Hoac chay local: `supabase start` roi `supabase db reset` (tu nap `seed_*.sql` theo config.toml).
- Kiem tra: `select count(*) from exercises;` -> 1324.
- Sinh lai seed: `python -I tools/gen_seed.py` (tu goc repo).

## 4. Lay thong tin ket noi cho backend
- Project Settings -> Database -> Connection string -> **Session pooler** (host dang `aws-0-<region>.pooler.supabase.com`, port 5432, user `postgres.<ref>`).
- Project Settings -> API -> `service_role` key (chi dung o backend, khong dua vao app/Git). `anon` key + Project URL dung cho client.
