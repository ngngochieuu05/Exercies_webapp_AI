# Nhật ký công việc FitAPP

Cập nhật: 2026-12-11. Tài liệu này ghi các mốc đã có trong lịch sử `dev2` và những thay đổi đang được đưa lên nhánh này. Đây là ghi chú triển khai, không chứa mật khẩu, khóa hoặc dữ liệu cá nhân.

## Các mốc đã có trong Git

| Mốc | Nội dung | Commit |
|---|---|---|
| Nền tảng | Chuyển sang Flutter và backend Java; tạo danh mục bài tập, hỗ trợ tiếng Việt/Anh và luật nhận dạng tư thế. | `6189f12`, `98772c2`, `ca3d65b` |
| Luồng người dùng | Nối lịch tập, ghi buổi tập, hồ sơ, mục tiêu, màn hình chính và các tính năng theo dõi. | `9e875ae`, `976462a`, `9709a79` |
| Dữ liệu sức khỏe | Thêm đề xuất kế hoạch, dữ liệu theo ngày, bữa ăn, giấc ngủ, ảnh tiến độ và tối ưu xử lý pose. | `3bc246a`, `df49ffe` |
| Giao diện và media | Thêm video bài tập, cải thiện chuyển cảnh/phông chữ; đổi tên và logo thành FitAPP; cập nhật giao diện và bữa ăn theo repo mẫu. | `7f77b17`, `1b49b97`, `1ef2a33`, `43e491b` |
| Backend | Chuyển backend từ Supabase sang SQL Server; giữ thư mục Supabase cũ để đối chiếu và chuyển dữ liệu. | `f830c85` |

## Đợt cập nhật này

- Bổ sung đường dẫn GIF theo `media_id` cho bài tập ExerciseDB; trang chi tiết ưu tiên video đã đối chiếu, sau đó mới hiển thị GIF tương ứng. Danh sách bài tập minh họa đánh dấu rõ Video hoặc GIF.
- Thêm `resolve_backend_port.ps1` và các script `run_app*.ps1` để dò backend đang phản hồi, chọn thiết bị Android và truyền `API_BASE_URL` khi chạy Flutter. Điện thoại cắm USB dùng `adb reverse`; máy ảo dùng `10.0.2.2`. Script `run.bat` khởi động backend và đọc `backend/.env`.
- Gắn ảnh thật cho 10 thực phẩm trong danh mục. Ảnh được đóng gói trong `assets/data/` để hiển thị offline, cắt kín khung tròn ở thẻ đề xuất, danh sách, lịch bữa ăn và trang chi tiết. Thay ảnh nhỏ/mờ hoặc không đúng món; [nguồn và giấy phép](FOOD_IMAGE_CREDITS.md).
- Cập nhật README thành trình tự chạy SQL Server → backend → Flutter máy ảo/điện thoại, kèm bước kiểm tra lỗi kết nối.

## Đã kiểm tra trong đợt ảnh món ăn

- `flutter test test/food_photos_test.dart`: 2 test đạt; kiểm tra 10 JPEG đóng gói và khung tròn.
- `flutter analyze` cho các widget ảnh món ăn: không có lỗi.
- `flutter build apk --debug --dart-define-from-file=app_config.json`: build thành công.
- Cài APK lên `emulator-5554` và quan sát màn hình bữa sáng: ảnh khoai lang, cơm gạo lứt và bông cải hiển thị trong khung tròn ở thẻ và danh sách.

## Giới hạn cần nhớ

- Mới có ảnh thật cho 10 thực phẩm đã ánh xạ bằng ID; món ngoài danh mục hoặc bản ghi bữa ăn cũ thiếu `food_id` vẫn dùng ảnh/icon dự phòng.
- GIF bài tập lấy qua mạng từ nguồn media; ảnh nào không tải được sẽ hiện trạng thái dự phòng. GIF không được đóng gói offline.
- Script tìm cổng backend lúc **chạy app**, không tự đổi cổng trong phiên app đang mở. Chạy lại sau khi đổi `PORT` hoặc kết nối lại USB.
- Backend cần SQL Server `FinApp` hoạt động và bảng đã được tạo. Firebase service account chỉ cần cho thông báo đẩy.
