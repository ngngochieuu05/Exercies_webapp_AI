# Exercies App (VLM)

Ứng dụng Flutter tập luyện và theo dõi sức khỏe. Model YOLOv8n-pose (ONNX) chạy trên thiết bị để đếm rep và nhắc sửa động tác. Java Spring Boot cung cấp API, lưu tài khoản và dữ liệu trong Microsoft SQL Server. Firebase Cloud Messaging dùng cho thông báo đẩy.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `lib/` | Flutter UI, logic, API client và bản dịch |
| `assets/data/` | Catalog 1.324 bài tập, luật pose, thực phẩm |
| `assets/models/` | Model ONNX trên máy |
| `backend/` | Java Spring Boot API và công cụ chuyển dữ liệu |
| `sqlserver/` | Schema SQL Server và hướng dẫn cài/chuyển dữ liệu |
| `supabase/` | Migration/seed của hệ cũ, giữ để đối chiếu và chuyển dữ liệu |
| `test/` | Test Flutter |

## Chạy

1. Làm theo [hướng dẫn cài đặt](docs/SETUP.md): cài SQL Server Express Database Engine, tạo database và áp schema. LocalDB đơn thuần chưa chạy được backend JDBC.
2. Nạp catalog và chuyển dữ liệu Supabase cũ theo [hướng dẫn SQL Server](sqlserver/README.md).
3. Chạy backend theo [backend/README.md](backend/README.md), mặc định dùng cổng 8081 nếu 8080 bận.
4. Chạy Flutter với `--dart-define-from-file=app_config.json` (emulator) hoặc `app_config.phone.json` (điện thoại thật).

Các file chứa mật khẩu/khóa đều được bỏ qua bởi Git. Không đặt mật khẩu SQL Server trong app Flutter. UI trong `lib/kit/` dựa trên repo `codeforany/fitness_workout_app_flutter_3_ui`; xem [ghi công UI](docs/UI_CREDITS.md).
