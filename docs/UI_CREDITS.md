# UI credits

- Bảng màu "neon sports" lấy từ bản Kotlin gốc của dự án (ui/theme/Color.kt).
- Ý tưởng bố cục dashboard/thẻ tham khảo: [bizz84/fitness_tracker_flutter](https://github.com/bizz84/fitness_tracker_flutter), MIT License (đã kiểm tra). Không sao chép mã; widget trong `lib/views/ui/` được viết lại.
- Đã loại: wger clients (AGPL-3), Nexc (GPL-3), UI kit CodeCanyon (trả phí), repo không rõ license.

## Icon
- lucide_icons_flutter 4.0.3 (MIT) - https://pub.dev/packages/lucide_icons_flutter - dung cho thanh dieu huong (dumbbell, heartPulse, activity); co san flame, timer, trophy, bike, footprints, personStanding.

## Dashboard tiến độ (đã xóa, xem tag old-ui-backup)
- Bố cục (thẻ chỉ số, biểu đồ, danh sách hoạt động gần đây) tham khảo từ [codeforany/fitness_workout_app_flutter_3_ui](https://github.com/codeforany/fitness_workout_app_flutter_3_ui). Repo này KHÔNG có license; người dùng cho phép dùng cho app cá nhân, cần xem xét lại nếu phát hành. Trên thực tế mã dashboard được viết lại gọn theo kiến trúc dự án (dữ liệu thật từ GET /workouts, màu từ theme, tiếng Việt); không chép asset của repo đó.
- Biểu đồ: fl_chart (MIT).

## Giao diện sáng/tối
- shared_preferences 2.5.6 (BSD-3, flutter.dev) - https://pub.dev/packages/shared_preferences - lưu chế độ giao diện. Icon lucide sun, moon, sunMoon (cùng gói lucide_icons_flutter). Bảng màu sáng tự thiết kế, giữ nhận diện lime/cyan.

## Lịch tập và chi tiết bài tập
- Bố cục tham khảo từ codeforany/fitness_workout_app_flutter_3_ui (https://github.com/codeforany/fitness_workout_app_flutter_3_ui): màn lịch tập theo ngày, form thêm lịch, chi tiết bài tập dạng các bước. Repo không có license; chủ dự án quyết định dùng làm nền cho app cá nhân. Toàn bộ mã trong `lib/features/schedule/` và `exercise_detail_screen.dart` được viết lại theo kiến trúc của app, không dùng thư viện calendar_agenda/dev_lib, không dùng asset hay dữ liệu của họ.

## UI kit chép nguyên (lib/views/)
- Mã trong `lib/views/` (common, common_widget, view), `assets/kit/` (ảnh, font Poppins) và `packages/calendar_agenda/` được CHÉP NGUYÊN từ codeforany/fitness_workout_app_flutter_3_ui (https://github.com/codeforany/fitness_workout_app_flutter_3_ui; calendar_agenda gốc: sud0su/calendar_agenda, có LICENSE kèm theo). Repo này KHÔNG có license: chỉ dùng cho app cá nhân (chủ dự án đã cho phép), PHẢI xem xét lại / thay thế trước khi phát hành.
- Chỉ sửa tối thiểu để biên dịch: đổi import, đường dẫn asset, API fl_chart 1.x, CarouselSliderController, material_ui. Dữ liệu gán cứng. `lib/views/**` và `packages/**` được loại khỏi `flutter analyze`.
- Điểm vào: nút "Giao diện mẫu (UI kit)" trên AppBar màn Thống kê.
- App chính nay mở thẳng kit (`lib/views/kit_app.dart`: MaterialApp lồng với theme sáng gốc, bỏ luồng đăng nhập trang trí, vào MainTabView). Thanh tab dưới của kit đã đổi sang dạng viên thuốc nổi. Giao diện cũ (4 tab) đã bị xóa khỏi nhánh chính; còn ở git tag `old-ui-backup`.
