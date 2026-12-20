# Backend Java + PostgreSQL

Flutter gọi Spring Boot API; chỉ backend kết nối PostgreSQL 18. Firebase vẫn dùng cho thông báo đẩy.

## Chạy cục bộ (macOS / Linux / Windows)

Cần **PostgreSQL 18** (cổng `5432`), **JDK 17** và Maven wrapper (`./mvnw` hoặc `mvnw.cmd`).

1. Tạo database `fitapp` và áp schema [postgres/schema.sql](../postgres/schema.sql):

```bash
psql -U postgres -c "CREATE DATABASE fitapp;"
psql -U postgres -d fitapp -f postgres/schema.sql
```

2. Sao chép `backend/.env.example` thành `backend/.env` và chỉnh `POSTGRES_JDBC_URL`, `POSTGRES_DB_USER`, `POSTGRES_DB_PASSWORD` nếu khác mặc định (`postgres` / `postgres`).

3. Nạp catalog sau khi áp schema: đặt `SEED_ENABLED=true` trong `backend/.env`, chạy backend một lần rồi đổi lại `false`. Seeder Java đọc `../assets/data/exercises.json`, `pose_rules.json` và `foods_usda_provenance.json`, chỉ thêm ID chưa có.

4. Khởi động backend từ thư mục gốc dự án:
   - macOS/Linux: `./run.sh`
   - Windows: `.\run.bat`

Kiểm tra API:

```bash
curl "http://localhost:8081/exercises?page=1&limit=3"
```

HTTP 503 nghĩa là kết nối DB lỗi.

## API

`/auth/*`: đăng ký, đăng nhập, đổi mật khẩu, đăng xuất. `/exercises`, `/pose-rules`, `/data/foods`: danh mục. `/profile`, `/home-daily`, `/workouts`: hồ sơ và tập luyện. `/data/*`: bữa ăn, giấc ngủ, số đo, cài đặt và ảnh (Bearer token). Chế độ khách lưu trên máy.

Chạy test từ thư mục `backend`: `./mvnw test` (hoặc `.\mvnw.cmd test` trên Windows).
