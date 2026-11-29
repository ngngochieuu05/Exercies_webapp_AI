# Nhắc giấc ngủ qua Firebase

## Đã nối
- Tài khoản đăng nhập: lịch ngủ và nhật ký đọc/ghi Supabase (`sleep_alarms`, `sleep_entries`), RLS theo `auth.uid()`.
- Khách: dữ liệu trên máy, nhắc bằng thông báo cục bộ.
- Backend kiểm tra mỗi 30 giây, gửi FCM riêng từng thiết bị. Tắt/xóa lịch ngăn các lần gửi sau. Tắt thông báo trong hồ sơ ngăn gửi. Nhật ký giao nhận tránh gửi trùng trong cùng lần chạy bình thường; FCM không bảo đảm exactly-once khi tiến trình chết ngay sau khi gửi.
- Một lần dùng đúng ngày chọn; báo thức qua nửa đêm dùng thứ của đêm bắt đầu. Chỉ gửi sự kiện trong 5 phút gần nhất; không bắn hàng loạt thông báo cũ khi server khởi động lại.
- Múi giờ là UTC offset của điện thoại tại lúc lưu lịch (Việt Nam +420 phút). Khi đi sang múi giờ khác hoặc qua DST cần mở và lưu lại lịch. Push cần mạng, không phải báo thức chính xác bảo đảm đánh thức.

## Cần setup tay
1. Firebase Console: tạo/chọn project, thêm Android app package `com.example.exercies_app_vlm`; tải `google-services.json` vào `android/app/google-services.json` (file hiện thiếu). Gradle đã có nhánh chỉ bật plugin khi file tồn tại.
2. Trong cùng project, Project settings > Service accounts > Generate new private key. Lưu riêng ở `secrets/firebase-service-account.json`, không commit hoặc gửi nội dung vào chat.
3. Đặt `FIREBASE_CREDENTIALS_PATH` trong cấu hình backend thành **đường dẫn tuyệt đối** tới file trên (file theo cấu hình hiện tại đang thiếu). Nếu dùng đường dẫn tương đối, nó được tính từ thư mục `backend` khi chạy `run.bat`.
4. Áp dụng `supabase/migrations/0006_sleep.sql`; backend có kết nối Postgres và `SUPABASE_URL` để xác minh JWT. Giữ backend chạy để scheduler hoạt động.
5. Build/cài lại app sau khi thêm JSON. Trên Android cho phép thông báo, đăng nhập tài khoản, mở lịch ngủ và đặt giờ sau hiện tại vài phút. Xác nhận khi app foreground/background và màn hình khóa. Tắt/xóa lịch rồi kiểm tra không gửi; thử tài khoản khác để kiểm tra cô lập.

Chưa có bằng chứng push đến thiết bị thật vì thiếu cấu hình Firebase. Unit test kiểm tra lịch qua nửa đêm, ngày lặp, một lần và bỏ qua thông báo cũ; không thay thế thử nghiệm FCM thật.
