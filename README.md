# FitAPP

Ứng dụng Flutter tập luyện và theo dõi sức khỏe. Model YOLOv8n-pose (ONNX) chạy trên thiết bị để đếm rep và nhắc sửa động tác. Backend Java Spring Boot lưu tài khoản và dữ liệu trong Microsoft SQL Server. Firebase Cloud Messaging dùng cho thông báo đẩy khi đã cấu hình.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `lib/` | Giao diện Flutter, logic, API client và bản dịch |
| `assets/data/` | Danh mục bài tập, luật pose, thực phẩm và ảnh món ăn |
| `assets/models/` | Model ONNX chạy trên thiết bị |
| `backend/` | Java Spring Boot API |
| `sqlserver/` | Schema và hướng dẫn cài SQL Server |
| `supabase/` | Migration/seed hệ cũ để đối chiếu khi chuyển dữ liệu |
| `test/` | Test Flutter |

## Chạy trên Windows

Chạy các lệnh PowerShell sau từ **thư mục gốc dự án**. Cần Flutter, Android SDK và JDK 17; điện thoại USB phải bật USB debugging. Với máy mới, làm [hướng dẫn cài SQL Server](sqlserver/SETUP_OTHER_WINDOWS_PC.md) trước: cài SQL Server Express Database Engine, bật TCP/IP cổng 1433, tạo database `FinApp` và chạy [schema.sql](sqlserver/schema.sql). `(localdb)\MSSQLLocalDB` không dùng được với cấu hình JDBC hiện tại.

### 1. Cấu hình backend

Nếu chưa có `backend/.env`, sao chép mẫu rồi kiểm tra `SQLSERVER_JDBC_URL` và `PORT`:

```powershell
Copy-Item .\backend\.env.example .\backend\.env
```

Mẫu dùng Windows Authentication của tài khoản chạy backend, database `FinApp`, cổng API 8081. Chỉ sửa `backend/.env` trên máy của anh; file này không được commit. Xem thêm [backend/README.md](backend/README.md).

Nếu database vừa tạo và chưa có danh mục, đặt `SEED_ENABLED=true` trong `backend/.env`, chạy backend **một lần**, sau đó đổi lại `false` và chạy lại. Seeder bổ sung bài tập, luật pose và thực phẩm còn thiếu; dữ liệu người dùng cũ cần chuyển riêng theo [hướng dẫn migration](sqlserver/README.md).

### 2. Khởi động backend

Mở cửa sổ PowerShell thứ nhất:

```powershell
.\run.bat
```

Giữ cửa sổ này mở. Script đọc `backend/.env` và chạy Spring Boot. Mở PowerShell thứ hai để kiểm tra, thay 8081 nếu `PORT` khác:

```powershell
Invoke-RestMethod 'http://localhost:8081/exercises?page=1&limit=3'
```

HTTP 200 với `total: 0` nghĩa là API kết nối được nhưng danh mục chưa được nạp. HTTP 503 thường là backend chưa kết nối được SQL Server; kiểm tra dịch vụ SQL, TCP 1433, tên database và quyền Windows của tài khoản chạy Java.

### 3. Chuẩn bị Flutter

```powershell
& 'C:\flutter\bin\flutter.bat' pub get
& 'C:\flutter\bin\flutter.bat' devices
```

Nếu Flutter nằm trong `PATH`, có thể dùng `flutter` thay cho đường dẫn trên. Các script chạy app đọc `app_config.json` hoặc `app_config.phone.json` nếu có, nhưng **tự đặt `API_BASE_URL`** theo backend vừa tìm được. Các file cấu hình riêng này không được commit. Có thể sao chép [app_config.example.json](app_config.example.json) nếu cần thêm cấu hình Flutter.

### 4. Chạy trên máy ảo Android

Mở máy ảo, sau đó ở PowerShell thứ hai chạy:

```powershell
.\run_app.emulator.ps1
```

Script tự chọn máy ảo, tìm cổng của backend đang trả dữ liệu hợp lệ và truyền địa chỉ `10.0.2.2:<cổng>` cho Flutter. Nếu có nhiều máy ảo, chỉ rõ ID từ `flutter devices`:

```powershell
.\run_app.emulator.ps1 -DeviceId emulator-5554
```

### 5. Chạy trên điện thoại thật

Cắm USB, chấp nhận hộp thoại USB debugging trên điện thoại, rồi chạy:

```powershell
.\run_app.phone.ps1
```

Script tự chọn điện thoại Android, dò cổng backend, thiết lập `adb reverse` và cho app gọi `127.0.0.1:<cổng>` qua USB. **Không cần chung Wi-Fi** khi dùng cách này. Nếu có nhiều điện thoại, thêm `-DeviceId <id>`.

Nếu không dùng USB, điện thoại và máy chạy backend cần cùng mạng; chỉ rõ IP LAN của máy backend:

```powershell
.\run_app.phone.ps1 -HostIp 192.168.1.10
```

Chế độ LAN có thể cần cho phép cổng API qua Windows Firewall. Các script **dò cổng khi khởi động app**; khi đổi cổng backend hoặc cắm lại USB, chạy lại script tương ứng để cập nhật kết nối.

## Kiểm tra và ghi chú

```powershell
& 'C:\flutter\bin\flutter.bat' test
& 'C:\flutter\bin\flutter.bat' analyze
```

Ảnh minh họa của 10 thực phẩm danh mục được đóng gói trong app và hiển thị offline; xem [nguồn ảnh](docs/FOOD_IMAGE_CREDITS.md). GIF bài tập lấy từ URL/ID media tương ứng và cần Internet. Giao diện trong `lib/kit/` dựa trên repo mẫu; xem [ghi công UI](docs/UI_CREDITS.md). [Nhật ký công việc](docs/WORK_LOG.md) ghi các mốc đã làm và giới hạn hiện tại.
