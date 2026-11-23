# Exercises API (Java 17 + Spring Boot 3)

Rewrite of the FastAPI backend. Spring JDBC -> Supabase Postgres, Firebase Admin SDK for FCM.

## Run

Needs JDK 17. Maven Wrapper is included (first run downloads Maven).

```powershell
# Windows PowerShell
$env:SUPABASE_DB_URL="jdbc:postgresql://db.<project>.supabase.co:5432/postgres?sslmode=require"
$env:SUPABASE_DB_USER="postgres"; $env:SUPABASE_DB_PASSWORD="..."
.\mvnw.cmd spring-boot:run        # or: .\mvnw.cmd package; java -jar target\exercises-api-1.0.0.jar
.\mvnw.cmd test                   # unit tests, no DB needed
```

## Env (see `.env.example`, never commit `.env`)

| Var | Meaning |
|---|---|
| `SUPABASE_DB_URL/USER/PASSWORD` | JDBC connection to Supabase Postgres |
| `PORT` | default 8080 |
| `FIREBASE_CREDENTIALS_PATH` | service-account JSON. Missing -> app still runs, push endpoints return 503 |
| `REMINDER_CRON` | Spring cron (6 fields), default `0 0 8 * * *`; `-` disables. Sends to topic `daily_reminder` |
| `REMINDER_ZONE` | default `Asia/Ho_Chi_Minh` |

The app starts even if the DB is down; DB endpoints then return 503 `{"detail": ...}`.
Errors are `{"detail": "..."}` (404, 422, 409, 502, 503), like FastAPI.

## Endpoints

`GET /exercises` (page, limit<=100, category, body_part, equipment, target, muscle_group; ILIKE %x%),
`/exercises/random`, `/exercises/{id}`, `/categories`, `/body-parts`, `/equipment`,
`GET /a2ui/dashboard`, `POST /chat` (alias `/a2ui/chat`),
`POST /devices/register`, `DELETE /devices/{token}`, `POST /workouts`, `GET /workouts?user_id=`, `POST /notifications/send`, `GET /notifications?limit=`.

```bash
curl "localhost:8080/exercises?page=1&limit=5&category=strength"
curl -XPOST localhost:8080/chat -H 'Content-Type: application/json' -d '{"message":"gợi ý bài tập"}'
curl -XPOST localhost:8080/chat -H 'Content-Type: application/json' -d '{"message":"suggest a workout","lang":"en"}'
curl "localhost:8080/a2ui/dashboard?lang=en"   # lang=en|vi, missing/unknown -> vi
curl -XPOST localhost:8080/devices/register -H 'Content-Type: application/json' \
  -d '{"fcm_token":"abc","platform":"android","user_id":"u1"}'
curl -XDELETE localhost:8080/devices/abc
curl -XPOST localhost:8080/workouts -H 'Content-Type: application/json' \
  -d '{"user_id":"u1","exercise_id":"0001","reps":12,"sets":3,"duration_sec":300}'
curl "localhost:8080/workouts?user_id=u1"
curl -XPOST localhost:8080/notifications/send -H 'Content-Type: application/json' \
  -d '{"title":"Hi","body":"Time to train","topic":"daily_reminder"}'   # or "token": "<fcm token>"
curl "localhost:8080/notifications?limit=50"   # newest first; limit 1..200 (default 50), else 422
```

## Differences from the old backend

- The background Google Translate of `instructions.vi` is dropped: the dataset already has `vi` (otherwise the client falls back to `en`).
- `/exercises` is ordered by `id` (stable pagination); `/exercises/random` picks in SQL.
