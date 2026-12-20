# FitAPP

FitAPP là ứng dụng di động giúp người dùng theo dõi việc tập luyện và chăm sóc sức khỏe hằng ngày. Các hoạt động, mục tiêu và tiến độ được tập hợp trong một giao diện thống nhất để người dùng dễ xem lại và duy trì thói quen.

## Tính năng

- **Trang chủ sức khỏe:** xem nhanh mục tiêu và hoạt động trong ngày như lượng nước, giấc ngủ, vận động và năng lượng tiêu hao.
- **Bài tập và kế hoạch cá nhân:** khám phá danh mục bài tập, xây dựng kế hoạch theo mục tiêu và theo dõi lịch tập.
- **Hỗ trợ tập luyện bằng camera:** nhận diện tư thế trực tiếp trên thiết bị bằng model ONNX để đếm lần lặp và hỗ trợ điều chỉnh động tác.
- **Theo dõi hoạt động:** lưu buổi tập, lịch sử tập và tiến độ cơ thể.
- **Dinh dưỡng:** ghi lại bữa ăn, khẩu phần và các chỉ số năng lượng, protein, chất béo, carbohydrate.
- **Giấc ngủ:** ghi thời lượng ngủ và quản lý lịch báo thức.
- **Ảnh tiến độ:** lưu ảnh theo các góc chụp để quan sát thay đổi theo thời gian.

## Tài khoản và khu vực quản trị

FitAPP có hai role: `USER` và `ADMIN`. Tài khoản user sử dụng các chức năng tập luyện và sức khỏe. Admin cũng có đầy đủ giao diện và chức năng của user, cùng một khu vực **Admin workspace** riêng trong mục **Hồ sơ** để phát triển thêm công cụ quản trị.

## Công nghệ

Ứng dụng được xây dựng bằng Flutter. Model nhận diện tư thế ONNX chạy trên thiết bị; backend Spring Boot cung cấp API; PostgreSQL lưu tài khoản và dữ liệu đồng bộ. Firebase Cloud Messaging có thể dùng cho thông báo đẩy khi được cấu hình.

## Cấu trúc dự án

- `lib/`: giao diện và logic Flutter.
- `assets/`: model, dữ liệu bài tập, quy tắc pose, thực phẩm và hình ảnh.
- `backend/`: API Spring Boot.
- `postgres/`: schema, migration và dữ liệu mẫu PostgreSQL.
- `docs/`: ghi công và ghi chú dự án.

## Tài liệu dự án

Hướng dẫn chạy backend và ứng dụng dành cho nhà phát triển nằm trong [backend/README.md](backend/README.md). Ghi công tài nguyên hình ảnh xem tại [docs/FOOD_IMAGE_CREDITS.md](docs/FOOD_IMAGE_CREDITS.md) và [docs/UI_CREDITS.md](docs/UI_CREDITS.md).
