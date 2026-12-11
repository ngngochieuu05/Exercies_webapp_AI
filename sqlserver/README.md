# Chuyển từ Supabase sang Microsoft SQL Server

Thư mục `supabase/` chứa migration và seed của hệ cũ. Dữ liệu người dùng thật ở PostgreSQL và Storage của project Supabase; chỉ sao chép các file SQL trong repo sẽ không chuyển được tài khoản, nhật ký hoặc ảnh.

## 1. Cài Database Engine

Java backend dùng Microsoft JDBC driver qua TCP; LocalDB `(localdb)\MSSQLLocalDB` không phù hợp. Trên máy mới, cài [SQL Server 2025 Express](https://www.microsoft.com/en-us/download/details.aspx?id=108836) và chọn **Database Engine**, instance `SQLEXPRESS`. LocalDB hiện có có thể giữ nguyên; dữ liệu nguồn Supabase cũng giữ nguyên.

Trong SQL Server Configuration Manager: `SQL Server Network Configuration > Protocols for SQLEXPRESS > TCP/IP > Enable`. Đặt IPAll TCP Port `1433` (xóa TCP Dynamic Ports), khởi động lại dịch vụ `SQL Server (SQLEXPRESS)`. Xác nhận bằng PowerShell: `Get-NetTCPConnection -LocalPort 1433`. Chỉ mở tường lửa nếu cần kết nối từ máy khác; điện thoại chỉ gọi Java API, không gọi SQL Server.

Tạo database `FinApp` trong SSMS. Mặc định backend dùng Windows Authentication của tài khoản chạy Java, không cần mật khẩu SQL. Tài khoản này cần quyền đọc/ghi `FinApp`; nếu dùng tài khoản khác, cấp `db_datareader` và `db_datawriter`. SQL Server Authentication (Mixed Mode) là lựa chọn thay thế khi đã cấu hình login riêng.

## 2. Tạo bảng và nạp danh mục

Mở [schema.sql](schema.sql) trong SQL Server Management Studio, chọn database `FinApp`, chạy toàn bộ. Có 17 bảng: tài khoản/phiên, bài tập/luật, hồ sơ, nhật ký tập, món ăn/bữa ăn, lịch ngủ, ảnh và thông báo.

Nếu cần giữ dữ liệu Supabase cũ, chạy bước 3 trước để giữ nguyên giá trị của từng bản ghi. Sau đó, sao chép `backend/.env.example` thành `backend/.env`, kiểm tra `SQLSERVER_JDBC_URL` trỏ đến `FinApp`, bật `SEED_ENABLED=true` và chạy `run.bat` một lần. Với Windows Authentication, để trống `SQLSERVER_DB_USER` và `SQLSERVER_DB_PASSWORD`. Seeder Java bổ sung bài tập, luật pose và thực phẩm còn thiếu từ `assets/data/`; chạy lại không nhân đôi ID.

## 3. Chuyển dữ liệu thật

Giữ Supabase cũ hoạt động. Đặt các biến môi trường **trên máy**, không đưa giá trị vào Git/chat:

- `LEGACY_POSTGRES_JDBC_URL`: URL JDBC PostgreSQL của project cũ.
- `LEGACY_POSTGRES_USER`, `LEGACY_POSTGRES_PASSWORD`: tài khoản DB cũ.
- `LEGACY_SUPABASE_URL`, `LEGACY_SUPABASE_SERVICE_ROLE_KEY`: chỉ dùng để tải ảnh trong hai bucket riêng `avatars` và `progress-photos`. Nếu không có ảnh, hai biến này không cần.
- `SQLSERVER_JDBC_URL`, `SQLSERVER_DB_USER`, `SQLSERVER_DB_PASSWORD`: đích SQL Server.

Chạy từ `backend`:

```powershell
.\mvnw.cmd -Plegacy-migration compile exec:java -Dexec.mainClass=com.exercises.LegacyMigration
```

Công cụ Java chỉ **đọc** Supabase, không xóa hoặc sửa nguồn. Nó nhập người dùng trước rồi các bảng dữ liệu theo thứ tự khóa ngoại, giữ nguyên ID, thử lại được (bỏ qua ID đã có), và tải file ảnh vào SQL Server. Công cụ dừng nếu có tài khoản không có BCrypt hash chuyển được hoặc thiếu quyền tải ảnh. Người dùng đăng nhập bằng mật khẩu cũ một lần và app buộc đặt mật khẩu mới; phiên cũ bị thu hồi.

Đối chiếu số dòng từng bảng, ảnh, một tài khoản thử và các API trước khi ngừng Supabase. Không xóa Supabase khi chưa kiểm tra xong.

## 4. Chạy app

Chạy `.\run_app.emulator.ps1` cho máy ảo hoặc `.\run_app.phone.ps1` cho điện thoại USB. Các script tự tìm cổng backend; máy ảo dùng `10.0.2.2`, điện thoại USB dùng `adb reverse`. Với điện thoại qua LAN, truyền `-HostIp <IP LAN máy backend>`. Backend không cần `SUPABASE_URL` hoặc publishable key; xem [README gốc](../README.md).

Nguồn tham khảo: [Microsoft JDBC không hỗ trợ LocalDB named pipe](https://github.com/microsoft/mssql-jdbc/issues/769), [cài SQL Server Express](https://www.microsoft.com/en-us/download/details.aspx?id=108836), [bật TCP/IP](https://learn.microsoft.com/en-us/sql/relational-databases/lesson-2-connecting-from-another-computer?view=sql-server-ver17).
