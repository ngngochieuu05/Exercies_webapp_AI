# Chạy dự án trên máy Windows khác

Các bước cài SQL Server chi tiết nằm trong [SETUP_OTHER_WINDOWS_PC.md](sqlserver/SETUP_OTHER_WINDOWS_PC.md).

## SQL Server

Cài SQL Server Express và bật TCP/IP trên cổng 1433. Tạo database `FinApp`, rồi áp `sqlserver/schema.sql` bằng SSMS. Tài khoản Windows chạy backend phải có quyền đọc/ghi `FinApp`. Nếu SQL Server nằm ở máy khác, đổi `localhost` trong JDBC URL thành tên máy hoặc IP SQL Server và cấp quyền cho tài khoản Windows từ máy chạy backend.

## Backend

Sao chép `backend/.env.example` thành `backend/.env` trên máy mới, rồi điền các giá trị riêng của máy vào đó. Sao chép `run_backend.other-machine.example.ps1` thành `run_backend.other-machine.ps1`. Script đọc các biến backend từ `backend/.env` trước khi chạy Maven; mặc định dùng Windows Authentication, cổng API 8081 và database `FinApp`. Đường dẫn Firebase chỉ cần khi dùng thông báo đẩy. Đặt `SEED_ENABLED=true` trong `.env` cho lần chạy đầu để nạp danh mục bài tập, luật pose và thực phẩm; sau đó đổi về `false`.

Chạy trong PowerShell tại thư mục dự án:

```powershell
.\run_backend.other-machine.ps1
```

Kiểm tra API bằng `Invoke-RestMethod 'http://localhost:8081/exercises?page=1&limit=3'`. Backend không tự đọc file `.env`; script PowerShell đặt biến môi trường trước khi khởi động Maven.

## Flutter

Máy ảo Android: sao chép `app_config.example.json` thành `app_config.json` rồi chạy:

```powershell
& 'C:\flutter\bin\flutter.bat' run -d emulator-5554 --dart-define-from-file=app_config.json
```

Điện thoại thật: sao chép `app_config.other-machine.phone.example.json` thành `app_config.other-machine.phone.json`; thay `192.168.1.100` bằng IP LAN của máy chạy backend rồi chạy `flutter run -d <device-id> --dart-define-from-file=app_config.other-machine.phone.json`. Điện thoại và máy tính cần cùng mạng, và tường lửa Windows phải cho phép truy cập API cổng 8081.

Các file cấu hình thật có thể chứa thông tin riêng của máy, nên không commit lên Git.
