# Dữ liệu món ăn thử nghiệm

10 thực phẩm lấy trực tiếp từ [USDA FoodData Central, SR Legacy tháng 04/2018](https://fdc.nal.usda.gov/download-datasets/), file `FoodData_Central_sr_legacy_food_json_2018-04.zip`. Mã dinh dưỡng USDA: 1008 (kcal), 1003 (protein), 1004 (fat), 1005 (carbohydrate). Giá trị gốc theo 100 g phần ăn được, trạng thái chế biến trong tên; không phải công thức món tổng hợp. Bản trích xuất và FDC ID nằm trong `assets/data/foods_usda_provenance.json` để kiểm tra nguồn, không dùng làm dữ liệu thay thế khi DB lỗi.

Chạy `supabase/migrations/0005_meals.sql`: tạo và seed `foods`, tạo `meal_entries`. App đọc catalog từ Supabase; tài khoản đăng nhập lưu/xóa kế hoạch lên DB và RLS chỉ cho truy cập dòng của chính mình. Khách lưu kế hoạch trên máy. Các kế hoạch cũ đang lưu cục bộ của tài khoản chưa được tự động nhập lên server.

Chọn món → nhập số gram → chọn giờ ăn → lưu. Giá trị dinh dưỡng nhật ký được làm tròn số nguyên theo khẩu phần, lưu kèm FDC ID và gram. Ảnh hiện dùng hình minh họa UI có sẵn. Mục tiêu dinh dưỡng ngày hiện là mốc cố định của UI, chưa phải tư vấn cá nhân hóa.

Kiểm tra: `flutter test test/food_repository_test.dart test/activity_store_test.dart test/activity_ui_test.dart`.
