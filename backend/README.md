# Backend Java + SQL Server

Flutter gọi Spring Boot API; chỉ backend kết nối SQL Server. Firebase vẫn dùng cho thông báo đẩy.

## Chạy trên Windows

Cần SQL Server Database Engine/Express có TCP, JDK 17 và Maven. LocalDB `(localdb)\MSSQLLocalDB` không tương thích với Microsoft JDBC driver; xem [hướng dẫn SQL Server](../sqlserver/README.md).

Tạo database `FinApp` trên instance `SQLEXPRESS` và áp [schema.sql](../sqlserver/schema.sql). Backend mặc định dùng Windows Authentication của tài khoản đang chạy Java, không cần mật khẩu SQL. TCP/IP phải bật ở cổng 1433. Từ thư mục gốc dự án chạy:

```powershell
.\run.bat
```

`run.bat` đọc `backend/.env` rồi chạy Maven. Nếu gọi `backend/mvnw.cmd` trực tiếp, phải tự đặt các biến môi trường trước vì Spring Boot không đọc `.env`.

Maven tự tải `mssql-jdbc_auth-12.6.4.x64.dll` vào `target/native` và đặt `java.library.path` cho tiến trình Spring Boot. Nếu tài khoản Windows khác chạy backend, tài khoản đó cũng cần quyền đọc/ghi `FinApp`. `trustServerCertificate=true` chỉ dùng khi thử trên máy với chứng chỉ tự ký; máy chủ thật dùng chứng chỉ TLS hợp lệ. Kiểm tra: `Invoke-RestMethod "http://localhost:8081/exercises?page=1&limit=3"`. HTTP 503 nghĩa là kết nối DB lỗi.

Nạp catalog sau khi áp schema: đặt `SEED_ENABLED=true` trong `backend/.env`, chạy `run.bat` một lần rồi đổi lại `false`. Seeder Java đọc `../assets/data/exercises.json`, `pose_rules.json` và `foods_usda_provenance.json`, chỉ thêm ID chưa có.

Chuyển tài khoản và dữ liệu người dùng từ Supabase: xem [sqlserver/README.md](../sqlserver/README.md). Giữ project Supabase cũ cho đến khi đối chiếu xong.

## API

`/auth/*`: đăng ký, đăng nhập, đổi mật khẩu, đăng xuất. `/exercises`, `/pose-rules`, `/data/foods`: danh mục. `/profile`, `/home-daily`, `/workouts`: hồ sơ và tập luyện. `/data/*`: bữa ăn, giấc ngủ, số đo, cài đặt và ảnh (Bearer token). Chế độ khách lưu trên máy.

Chạy test từ thư mục `backend`: `.\mvnw.cmd test`.
