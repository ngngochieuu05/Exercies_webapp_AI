# Chuyển từ Supabase sang Microsoft SQL Server

Thư mục `supabase/` chứa migration và seed của hệ cũ. Dữ liệu người dùng thật ở PostgreSQL và Storage của project Supabase; chỉ sao chép các file SQL trong repo sẽ không chuyển được tài khoản, nhật ký hoặc ảnh.

## 1. Cài Database Engine

Máy hiện chỉ thấy `(localdb)\\MSSQLLocalDB` và SQL Writer. Java backend dùng Microsoft JDBC driver qua TCP, nên cài [SQL Server 2025 Express](https://www.microsoft.com/en-us/download/details.aspx?id=108836) và chọn **Database Engine**, instance `SQLEXPRESS`. LocalDB hiện có có thể giữ nguyên; dữ liệu nguồn Supabase cũng giữ nguyên.

Trong SQL Server Configuration Manager: `SQL Server Network Configuration > Protocols for SQLEXPRESS > TCP/IP > Enable`. Đặt IPAll TCP Port `1433` (xóa TCP Dynamic Ports), khởi động lại dịch vụ `SQL Server (SQLEXPRESS)`. Xác nhận bằng PowerShell: `Get-NetTCPConnection -LocalPort 1433`. Chỉ mở tường lửa nếu cần kết nối từ máy khác; điện thoại chỉ gọi Java API, không gọi SQL Server.

Bật SQL Server Authentication (Mixed Mode) nếu muốn dùng tài khoản SQL. Tạo database `Exercises` và login riêng `exercises_api` trong SSMS. Login cần quyền đọc/ghi các bảng. Có thể dùng tài khoản quản trị để áp schema, sau đó cấp `db_datareader` và `db_datawriter` cho `exercises_api`.

## 2. Tạo bảng và nạp danh mục

Mở [schema.sql](schema.sql) trong SQL Server Management Studio, chọn database `Exercises`, chạy toàn bộ. Có 17 bảng: tài khoản/phiên, bài tập/luật, hồ sơ, nhật ký tập, món ăn/bữa ăn, lịch ngủ, ảnh và thông báo.

Nếu cần giữ dữ liệu Supabase cũ, chạy bước 3 trước để giữ nguyên giá trị của từng bản ghi. Sau đó, trong thư mục `backend`, đặt `SQLSERVER_JDBC_URL`, `SQLSERVER_DB_USER`, `SQLSERVER_DB_PASSWORD` như [backend/README.md](../backend/README.md), bật `SEED_ENABLED=true` và chạy backend một lần. Seeder Java bổ sung bài tập, luật pose và thực phẩm còn thiếu từ `assets/data/`; chạy lại không nhân đôi ID.

## 3. Chuyển dữ liệu thật

Giữ Supabase cũ hoạt động. Đặt các biến môi trường **trên máy**, không đưa giá trị vào Git/chat:

- `LEGACY_POSTGRES_JDBC_URL`: URL JDBC PostgreSQL của project cũ.
- `LEGACY_POSTGRES_USER`, `LEGACY_POSTGRES_PASSWORD`: tài khoản DB cũ.
- `LEGACY_SUPABASE_URL`, `LEGACY_SUPABASE_SERVICE_ROLE_KEY`: chỉ dùng để tải ảnh trong hai bucket riêng `avatars` và `progress-photos`. Nếu không có ảnh, hai biến này không cần.
- `SQLSERVER_JDBC_URL`, `SQLSERVER_DB_USER`, `SQLSERVER_DB_PASSWORD`: đích SQL Server.

Chạy từ `backend`:

```powershell
.\\mvnw.cmd -Plegacy-migration compile exec:java -Dexec.mainClass=com.exercises.LegacyMigration
```

Công cụ Java chỉ **đọc** Supabase, không xóa hoặc sửa nguồn. Nó nhập người dùng trước rồi các bảng dữ liệu theo thứ tự khóa ngoại, giữ nguyên ID, thử lại được (bỏ qua ID đã có), và tải file ảnh vào SQL Server. Công cụ dừng nếu có tài khoản không có BCrypt hash chuyển được hoặc thiếu quyền tải ảnh. Người dùng đăng nhập bằng mật khẩu cũ một lần và app buộc đặt mật khẩu mới; phiên cũ bị thu hồi.

Đối chiếu số dòng từng bảng, ảnh, một tài khoản thử và các API trước khi ngừng Supabase. Không xóa Supabase khi chưa kiểm tra xong.

## 4. Chạy app

Emulator dùng `API_BASE_URL=http://10.0.2.2:8081`; điện thoại thật dùng IP LAN của máy chạy backend, ví dụ `http://192.168.x.x:8081`. Backend mới không cần `SUPABASE_URL` hoặc publishable key.

Nguồn tham khảo: [Microsoft JDBC không hỗ trợ LocalDB named pipe](https://github.com/microsoft/mssql-jdbc/issues/769), [cài SQL Server Express](https://www.microsoft.com/en-us/download/details.aspx?id=108836), [bật TCP/IP](https://learn.microsoft.com/en-us/sql/relational-databases/lesson-2-connecting-from-another-computer?view=sql-server-ver17).
