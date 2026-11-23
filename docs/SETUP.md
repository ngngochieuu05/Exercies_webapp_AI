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
| FIREBASE_CREDENTIALS_PATH | duong dan service account JSON |
| PORT | 8080 |

## 4. Chay
- Backend: vao `backend/`, nap bien moi truong, dung Maven Wrapper (JDK 17, khong can cai Maven): `.\mvnw.cmd spring-boot:run` (Windows) hoac `./mvnw spring-boot:run`. Build jar: `.\mvnw.cmd package`. Chi tiet xem `backend/README.md`.
- App: `flutter pub get` roi `flutter run`. Emulator Android goi backend qua `http://10.0.2.2:8080`; may that dung IP LAN cua may chay backend.

## 5. Assets trong app
`pubspec.yaml` can khai bao `assets/data/` va `assets/models/` (do model YOLOv8n-pose ONNX va exercises.json).
