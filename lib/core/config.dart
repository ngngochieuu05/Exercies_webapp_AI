/// Địa chỉ backend. Android emulator: 10.0.2.2 trỏ về máy host.
/// Đổi bằng: flutter run --dart-define=API_BASE_URL=http://192.168.1.12:8081
const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8081');
