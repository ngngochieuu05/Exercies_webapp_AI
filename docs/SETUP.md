# Cài đặt dự án

Thứ tự lệnh chạy hằng ngày nằm ở [README gốc](../README.md). Tài liệu này ghi các cấu hình cần làm khi cài trên máy Windows mới.

## SQL Server

Cài SQL Server Express Database Engine, bật TCP/IP cổng 1433, tạo database `FinApp` rồi áp [schema.sql](../sqlserver/schema.sql). Xem [hướng dẫn từng bước](../sqlserver/SETUP_OTHER_WINDOWS_PC.md). Backend Java hiện dùng Windows Authentication; tài khoản chạy Java cần quyền đọc/ghi `FinApp`. LocalDB `(localdb)\MSSQLLocalDB` không dùng được với cấu hình JDBC này.

Sao chép `backend/.env.example` thành `backend/.env`, kiểm tra `SQLSERVER_JDBC_URL`, `PORT` và `SEED_ENABLED`. File `.env` không được commit. Nếu cần giữ dữ liệu Supabase cũ, làm theo [hướng dẫn chuyển dữ liệu](../sqlserver/README.md) trước khi ngừng project cũ.

## Backend và Flutter

Từ thư mục gốc, chạy `.\run.bat` để nạp `backend/.env` rồi mở Spring Boot. Kiểm tra `http://localhost:<PORT>/exercises?page=1&limit=3`. HTTP 503 thường báo SQL Server chưa kết nối được.

Sau khi `flutter pub get`, chạy `.\run_app.emulator.ps1` cho máy ảo hoặc `.\run_app.phone.ps1` cho điện thoại cắm USB. Các script tự tìm cổng API và truyền `API_BASE_URL` cho Flutter. Điện thoại USB dùng `adb reverse`, không cần chung Wi-Fi. Nếu dùng LAN, truyền `-HostIp <IP LAN máy backend>`. Chạy lại script khi backend đổi cổng hoặc cắm lại USB.

## Firebase (tùy chọn)

Để bật thông báo đẩy, đặt `google-services.json` vào `android/app/` và cấu hình `FIREBASE_CREDENTIALS_PATH` cho backend. Không có service account, app vẫn chạy nhưng endpoint push trả 503. Không commit các file khóa.
