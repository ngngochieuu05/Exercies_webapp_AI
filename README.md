# FitAPP

FitAPP là ứng dụng Flutter theo dõi luyện tập và sức khỏe. App gồm nhật ký tập, bài tập, kế hoạch cá nhân, bữa ăn, giấc ngủ, số đo cơ thể và ảnh tiến độ. Model pose ONNX chạy trực tiếp trên thiết bị. Backend Spring Boot cung cấp API và lưu dữ liệu trong PostgreSQL.

## Thành phần

| Đường dẫn | Nội dung |
| --- | --- |
| `lib/` | Giao diện Flutter, quản lý phiên, dữ liệu và API client |
| `assets/` | Model ONNX, danh mục bài tập, quy tắc pose, thực phẩm và ảnh |
| `backend/` | Java 17, Spring Boot API |
| `postgres/` | Schema, migration PostgreSQL và seed dữ liệu demo |
| `android/`, `ios/` | Cấu hình ứng dụng di động |
| `docs/` | Ghi công và ghi chú dự án |

## Yêu cầu

- Flutter SDK và Android SDK (để chạy Android).
- JDK 17; backend dùng Maven Wrapper đi kèm.
- PostgreSQL 18, mặc định nghe ở `localhost:5432`.
- ADB và cáp USB nếu chạy trên điện thoại Android.

## Cài đặt lần đầu

### 1. Tạo database PostgreSQL

Tạo database `fitapp`, sau đó áp schema từ thư mục gốc dự án:

```bash
createdb -U postgres fitapp
psql -U postgres -d fitapp -f postgres/schema.sql
```

Nếu database đã tồn tại từ phiên bản cũ, chạy migration role:

```bash
psql -U postgres -d fitapp -f postgres/migrations/002_app_user_roles.sql
```

### 2. Cấu hình backend

Tạo file môi trường riêng từ mẫu và chỉnh thông tin kết nối PostgreSQL:

```bash
cp backend/.env.example backend/.env
```

Các biến chính:

- `POSTGRES_JDBC_URL`: mặc định `jdbc:postgresql://localhost:5432/fitapp`.
- `POSTGRES_DB_USER`, `POSTGRES_DB_PASSWORD`: tài khoản PostgreSQL.
- `PORT`: cổng API, mặc định `8081`.
- `SEED_ENABLED`: bật nạp catalog bài tập/thực phẩm khi khởi tạo database mới.
- `FIREBASE_CREDENTIALS_PATH`: đường dẫn JSON service account nếu cần gửi push notification.

`backend/.env` chứa cấu hình riêng của máy và không được commit. Nếu cần nạp catalog ban đầu, đặt `SEED_ENABLED=true`, khởi động backend một lần, rồi đổi lại `false`.

### 3. Khởi động backend

Chạy từ thư mục gốc:

```bash
# macOS / Linux
./run.sh

# Windows
.\run.bat
```

Kiểm tra API từ terminal khác:

```bash
curl "http://localhost:8081/exercises?page=1&limit=3"
```

Nếu không kết nối được, kiểm tra PostgreSQL, tên database, thông tin trong `backend/.env` và cổng `8081`.

### 4. Cài dependency Flutter

```bash
flutter pub get
flutter devices
```

## Chạy ứng dụng

### Android Emulator

Mở emulator rồi chạy:

```bash
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8081
```

Thay `emulator-5554` bằng ID hiện trong `flutter devices`.

### Điện thoại Android qua USB

Bật **Developer options** và **USB debugging**, cắm điện thoại, chấp nhận hộp thoại cho phép debugging rồi chạy:

```bash
adb devices
adb reverse tcp:8081 tcp:8081
flutter run -d <device-id> --dart-define=API_BASE_URL=http://127.0.0.1:8081
```

Thay `<device-id>` bằng ID từ `adb devices` hoặc `flutter devices`. Với Windows, có thể dùng `run_app.phone.ps1`; emulator có script `run_app.emulator.ps1`. Chạy backend trước khi mở app.

### Build APK debug

```bash
flutter build apk --debug --dart-define=API_BASE_URL=http://127.0.0.1:8081
```

APK nằm tại `build/app/outputs/flutter-apk/app-debug.apk`.

## Tài khoản và role

Backend lưu role `ADMIN` hoặc `USER` trong `app_users`. Đăng ký qua app luôn tạo tài khoản `USER`; không thể tự chọn `ADMIN` trong request đăng ký. Admin dùng đầy đủ giao diện user và có mục **Admin workspace** trong tab **Hồ sơ** để mở khu vực quản trị riêng.

Có thể tạo user bằng luồng đăng ký trong app. Để cấp quyền admin cho tài khoản đáng tin cậy, cập nhật role trực tiếp trong PostgreSQL:

```sql
UPDATE app_users SET role = 'ADMIN' WHERE email = 'admin@example.com';
```

Sau khi đổi role, đăng xuất rồi đăng nhập lại trong app để tải role mới. Không lưu mật khẩu hoặc file cấu hình riêng trong Git.

### Dữ liệu demo cho user cục bộ

Sau khi đã tạo tài khoản `user@fitapp.local` và có hồ sơ, có thể nạp dữ liệu màn hình mẫu:

```bash
psql -U postgres -d fitapp -f postgres/seed_demo_user.sql
```

Script có thể chạy lại mà không nhân đôi các bản ghi mẫu. Script không tạo ảnh tiến độ hoặc token thiết bị giả.

## Kiểm tra và ghi công

```bash
flutter analyze
flutter test
```

```bash
cd backend
./mvnw test
```

Ảnh thực phẩm xem [docs/FOOD_IMAGE_CREDITS.md](docs/FOOD_IMAGE_CREDITS.md); ghi công giao diện xem [docs/UI_CREDITS.md](docs/UI_CREDITS.md).
