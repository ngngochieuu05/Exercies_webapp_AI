# Huong dan cai dat

## 1. Supabase
Xem `supabase/README.md`: tao project, chay `migrations/0001_init.sql`, import `seed_*.sql`, lay Session pooler connection string.

## 2. Firebase
1. https://console.firebase.google.com -> Add project.
2. Project settings -> Cloud Messaging: dam bao Firebase Cloud Messaging API (V1) da bat.
3. Them app Android (package name trong `android/app/build.gradle.kts`), tai `google-services.json` dat vao `android/app/`.
4. Cai FlutterFire CLI va chay trong thu muc goc: `dart pub global activate flutterfire_cli` roi `flutterfire configure` (sinh `lib/firebase_options.dart`).
5. Backend: Project settings -> Service accounts -> Generate new private key -> luu thanh `secrets/firebase-service-account.json` (khong commit).

## 3. Bien moi truong backend
Sao chep `.env.example` thanh `.env` va dien gia tri:

| Bien | Y nghia |
|---|---|
| SUPABASE_DB_URL | JDBC URL Session pooler |
| SUPABASE_DB_USER | `postgres.<project-ref>` |
| SUPABASE_DB_PASSWORD | mat khau database |
| SUPABASE_URL | `https://<project-ref>.supabase.co` - backend xac thuc access token Supabase Auth qua JWKS (`/auth/v1/.well-known/jwks.json`) |
| SUPABASE_JWT_SECRET | (tuy chon) JWT secret cu (HS256) cho project Supabase dung legacy key |
| FIREBASE_CREDENTIALS_PATH | duong dan service account JSON |
| PORT | 8080 |

## 4. Chay
- Backend: vao `backend/`, nap bien moi truong, dung Maven Wrapper (JDK 17, khong can cai Maven): `.\mvnw.cmd spring-boot:run` (Windows) hoac `./mvnw spring-boot:run`. Build jar: `.\mvnw.cmd package`. Chi tiet xem `backend/README.md`.
- App: `flutter pub get` roi `flutter run`. Emulator Android goi backend qua `http://10.0.2.2:8080`; may that dung IP LAN cua may chay backend.

## 5. Assets trong app
`pubspec.yaml` can khai bao `assets/data/` va `assets/models/` (do model YOLOv8n-pose ONNX va exercises.json).

## Đa ngôn ngữ (vi / en)

- Chuỗi giao diện nằm trong `lib/l10n/app_en.arb` (mẫu) và `app_vi.arb`; sau khi sửa chạy `flutter gen-l10n` (sinh `lib/l10n/app_localizations*.dart`). Dùng trong code: `context.l10n.tenKhoa` (extension ở `lib/core/locale_mode.dart`). Chuỗi có tham số dùng placeholder ICU, số nhiều dùng `{n, plural, =1{...} other{...}}`.
- Thêm chuỗi mới: thêm khóa camelCase vào CẢ HAI file arb (kèm `@khoa` có `placeholders` ở file en nếu có tham số).
- Thêm ngôn ngữ mới: tạo `app_<ma>.arb` (vd `app_fr.arb`); nó tự vào `supportedLocales`. Cần thêm tùy chọn trong `LanguageButton` (`lib/ui/settings_buttons.dart`) và nhánh trong `appLang` (`lib/core/locale_mode.dart`, hiện chỉ vi/en), cùng các trường `*_<ma>` cho dữ liệu bài tập/luật pose nếu muốn.
- Dùng AI dịch cho phần mới thêm (tùy chọn): `dart pub global activate arb_translate`, rồi `arb_translate` (cần khóa API Gemini/OpenAI, theo hướng dẫn của gói) — nó chỉ điền các khóa còn thiếu trong file arb đích; nên đọc lại bản dịch.
- Dữ liệu luật pose: `steps_en`/`tips_en`/`message_en`/`label_en` trong `assets/data/pose_rules.json`; sau khi sửa chạy `python -I tools/validate_rules.py` và `python -I tools/gen_rules_seed.py`.
