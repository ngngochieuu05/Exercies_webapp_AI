# Cài đặt dự án

## 1. SQL Server

Làm theo [sqlserver/README.md](../sqlserver/README.md): cài SQL Server Express Database Engine, bật TCP, tạo database `Exercises`, chạy [schema.sql](../sqlserver/schema.sql). `(localdb)\\MSSQLLocalDB` không kết nối được bằng driver JDBC hiện tại.

Backend Java đọc `SQLSERVER_JDBC_URL`, `SQLSERVER_DB_USER`, `SQLSERVER_DB_PASSWORD`, `PORT` từ biến môi trường. Sao chép mẫu [backend/.env.example](../backend/.env.example) để tham khảo; tuyệt đối không commit mật khẩu. Nếu muốn giữ dữ liệu cũ, chạy Java `LegacyMigration` theo hướng dẫn SQL Server trước khi ngừng Supabase.

## 2. Firebase (nếu cần push)

Tạo project Firebase, thêm Android app theo package trong `android/app/build.gradle.kts`, đặt `google-services.json` vào `android/app/`. Tạo service account và đặt đường dẫn ở `FIREBASE_CREDENTIALS_PATH` của backend. Không có service account thì app vẫn chạy, nhưng endpoint push trả 503.

## 3. Chạy backend

Từ `backend/`, đặt biến môi trường SQL Server trong PowerShell rồi chạy `.\\mvnw.cmd spring-boot:run`. Xem lệnh đầy đủ trong [backend/README.md](../backend/README.md). Thường dùng `PORT=8081` nếu 8080 đang bận. Thử `Invoke-RestMethod "http://localhost:8081/exercises?page=1&limit=3"`.

## 4. Chạy Flutter

```powershell
& 'C:\\flutter\\bin\\flutter.bat' pub get
& 'C:\\flutter\\bin\\flutter.bat' run -d <device-id> --dart-define-from-file=app_config.json
```

`app_config.json` cho emulator: `API_BASE_URL=http://10.0.2.2:8081`. Điện thoại thật dùng `app_config.phone.json` với IP LAN của máy backend và cùng Wi-Fi. App không cần khóa Supabase. Lấy ID bằng `flutter devices`.

## 5. Dữ liệu và ngôn ngữ

Catalog bài tập, pose và thực phẩm nằm trong `assets/data/`; chạy `SEED_ENABLED=true` một lần để nạp vào SQL Server. Chuỗi giao diện nằm ở `lib/l10n/app_en.arb`, `app_vi.arb`; cập nhật cả hai khi thêm tính năng.
