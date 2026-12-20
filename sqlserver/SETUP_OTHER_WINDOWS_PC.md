# Cài SQL Server cho dự án trên máy Windows khác

Hướng dẫn này dành cho máy Windows chạy **cả SQL Server Express và backend Java**. Backend dùng Windows Authentication của người mở PowerShell, không cần tạo tài khoản SQL hoặc lưu mật khẩu DB.

## 1. Cài phần mềm

1. Cài SQL Server 2025 Express, chọn **Database Engine Services** và instance `SQLEXPRESS`. Khi cài, thêm tài khoản Windows hiện tại vào **SQL Server administrators**. Có thể chọn thư mục dữ liệu trên ổ E.
2. Cài SQL Server Management Studio (SSMS), JDK 17 và Maven (hoặc dùng `backend/mvnw.cmd`).
3. Mở SSMS, kết nối `localhost\SQLEXPRESS` bằng **Windows Authentication**. SSMS và SQL Server có thể có số phiên bản khác nhau.

## 2. Bật TCP cho backend Java

Trong **SQL Server 2025 Configuration Manager**:

1. Vào **SQL Server Network Configuration → Protocols for SQLEXPRESS** và bật **TCP/IP**.
2. Mở **TCP/IP → Properties → IP Addresses**. Ở **IPAll**, xóa giá trị **TCP Dynamic Ports**, đặt **TCP Port** thành `1433`. Nếu **Listen All = No**, kiểm tra các mục IP đang dùng cũng được bật.
3. Vào **SQL Server Services**, khởi động lại **SQL Server (SQLEXPRESS)**.

Kiểm tra trong PowerShell:

```powershell
Get-Service -Name 'MSSQL$SQLEXPRESS'
Test-NetConnection localhost -Port 1433
```

Dòng dịch vụ phải là `Running`; `TcpTestSucceeded` phải là `True`. [Microsoft hướng dẫn cấu hình cổng TCP](https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/configure-a-server-to-listen-on-a-specific-tcp-port?view=sql-server-ver17).

## 3. Tạo database và 17 bảng

Trong SSMS, bấm phải **Databases → New Database**, đặt tên `FinApp`. Sau khi tạo:

1. Mở file [schema.sql](schema.sql) trong SSMS.
2. Chọn database `FinApp` ở ô chọn database phía trên cửa sổ truy vấn.
3. Bấm **Execute**. Bấm phải **FinApp → Refresh**, mở **Tables**; phải thấy 17 bảng.

Có thể dùng PowerShell từ thư mục gốc dự án nếu máy đã có `sqlcmd`:

```powershell
sqlcmd -S 'localhost\SQLEXPRESS' -E -b -Q "IF DB_ID(N'FinApp') IS NULL CREATE DATABASE [FinApp];"
sqlcmd -S 'localhost\SQLEXPRESS' -E -d FinApp -b -i '.\sqlserver\schema.sql'
sqlcmd -S 'localhost\SQLEXPRESS' -E -d FinApp -b -W -h -1 -Q "SET NOCOUNT ON; SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo');"
```

Lệnh cuối phải in `17`. Tham số `-E` dùng tài khoản Windows đang đăng nhập.

## 4. Cấp quyền Windows cho backend

Nếu chạy backend bằng **cùng tài khoản Windows đã thêm vào SQL Server administrators** ở bước cài, tài khoản đó đã truy cập được `FinApp`. Nếu chạy bằng tài khoản Windows khác, trong SSMS vào **Security → Logins → New Login**, chọn **Windows authentication** và tài khoản đó; ở **User Mapping**, tích `FinApp` và cấp `db_datareader`, `db_datawriter`. [Microsoft hướng dẫn tạo login](https://learn.microsoft.com/en-us/sql/relational-databases/security/authentication-access/create-a-login?view=sql-server-ver17).

## 5. Cấu hình và chạy backend

Sao chép `backend/.env.example` thành `backend/.env` trên máy mới. Kiểm tra các dòng:

```dotenv
SQLSERVER_JDBC_URL=jdbc:sqlserver://localhost:1433;databaseName=FinApp;encrypt=true;trustServerCertificate=true;integratedSecurity=true
SQLSERVER_DB_USER=
SQLSERVER_DB_PASSWORD=
PORT=8081
```

`trustServerCertificate=true` dành cho máy phát triển dùng chứng chỉ tự ký. Từ thư mục gốc dự án, chạy script backend hiện có:

```powershell
.\run.bat
```

Script đọc `backend/.env` và chạy Maven. Maven tự tải DLL xác thực Windows của Microsoft vào `backend/target/native`. Giữ cửa sổ backend mở và kiểm tra bằng PowerShell khác:

```powershell
Invoke-RestMethod 'http://localhost:8081/exercises?page=1&limit=3'
```

Trả về HTTP 200 với danh sách rỗng vẫn cho thấy backend kết nối DB thành công. Để nạp danh mục bài tập và thực phẩm đi kèm dự án, đặt `SEED_ENABLED=true` trong `backend/.env`, khởi động backend một lần, rồi đổi lại `false`. Dữ liệu người dùng cũ từ Supabase cần chuyển riêng theo [hướng dẫn chuyển dữ liệu](README.md).

## 6. Chạy Flutter

Máy ảo Android chạy `.\run_app.emulator.ps1`; điện thoại cắm USB chạy `.\run_app.phone.ps1`. Các script tự tìm cổng backend và truyền `API_BASE_URL`; điện thoại USB dùng `adb reverse` nên không cần cùng Wi-Fi. Nếu chạy điện thoại qua LAN, dùng `.\run_app.phone.ps1 -HostIp <IP LAN máy backend>` và cho phép cổng API qua Windows Firewall nếu cần. Xem [README gốc](../README.md) để biết thứ tự lệnh. App không kết nối trực tiếp đến SQL Server.

Nếu SQL Server đặt trên **máy riêng**, Windows Authentication cần cấu hình quyền cho tài khoản chạy backend ở cả hai máy (thường qua domain). Khi đó đổi `localhost` trong JDBC URL thành địa chỉ máy DB và mở cổng DB chỉ cho máy backend.
