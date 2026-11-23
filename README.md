# Exercies App (VLM)

Ứng dụng tập luyện: app Flutter (Android) nhận diện tư thế bằng YOLOv8n-pose (ONNX, chạy trên máy) để đếm rep và nhắc sửa động tác, kèm backend Java Spring Boot, cơ sở dữ liệu Supabase (PostgreSQL) và thông báo đẩy Firebase Cloud Messaging (FCM).

## Cấu trúc thư mục

| Thư mục | Nội dung |
|---|---|
| `lib/` | Mã nguồn app Flutter (`features/`, `data/`, `core/`, `l10n/`, `kit/`, `ui/`) |
| `lib/kit/` | UI chép từ repo `codeforany/fitness_workout_app_flutter_3_ui` (xem `docs/UI_CREDITS.md`) |
| `assets/` | Dữ liệu bài tập (`data/`), model ONNX (`models/`), hình ảnh |
| `model/` | Model YOLOv8n-pose gốc (`.pt`) và script xuất ONNX |
| `backend/` | Backend Java Spring Boot (Maven Wrapper, JDK 17) |
| `supabase/` | Migration SQL, seed dữ liệu, hướng dẫn tạo project |
| `tools/` | Script Python tạo/dịch/nạp dữ liệu seed |
| `packages/calendar_agenda/` | Package Flutter cục bộ |
| `docs/` | `SETUP.md` (cài đặt), `UI_CREDITS.md` |
| `test/` | Test của app Flutter |

## Cách chạy

1. Làm theo `docs/SETUP.md` (Supabase, Firebase, biến môi trường).
2. Backend: sao chép `.env.example` thành `.env`, điền giá trị rồi chạy `run.bat` (Windows) hoặc xem `backend/README.md`.
3. App: `flutter pub get` rồi `flutter run` (đổi địa chỉ backend bằng `--dart-define=API_BASE_URL=...`).

## Lưu ý

- Repo không chứa khóa/bí mật. Bạn cần tự tạo project Supabase và Firebase của riêng mình, rồi điền `.env`, `android/app/google-services.json`, `lib/firebase_options.dart` và file service account (đặt trong `secrets/`); các file này đã nằm trong `.gitignore`.
- `lib/kit/` là UI chép từ `codeforany/fitness_workout_app_flutter_3_ui`. Repo gốc không có license nên chưa rõ điều khoản tái sử dụng; xem `docs/UI_CREDITS.md`.
