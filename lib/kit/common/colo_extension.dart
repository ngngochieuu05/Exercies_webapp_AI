
import 'package:material_ui/material_ui.dart';

class TColor {
  static Color get primaryColor1 => const Color(0xff92A3FD);
  static Color get primaryColor2 => const Color(0xff9DCEFF);

  static Color get secondaryColor1 => const Color(0xffC58BF2);
  static Color get secondaryColor2 => const Color(0xffEEA4CE);


  static List<Color> get primaryG => [ primaryColor2, primaryColor1 ];
  static List<Color> get secondaryG => [secondaryColor2, secondaryColor1];

  /// Kit đang ở giao diện tối; KitApp đặt lại trước mỗi lần build (getter không có context).
  static bool dark = false;

  // black = màu chữ, white = nền trang/thẻ, lightGray = nền ô nhập; tự đảo theo [dark].
  // Chữ/icon nằm trên gradient màu thì dùng Colors.white, không dùng TColor.white.
  static Color get black => dark ? const Color(0xffF2F2F4) : const Color(0xff1D1617);
  static Color get gray => dark ? const Color(0xffA9A2A5) : const Color(0xff786F72);
  static Color get white => dark ? const Color(0xff141218) : Colors.white;
  /// Nền thẻ nổi trên trang (có bóng); tối thì sáng hơn nền trang để còn thấy khung.
  static Color get card => dark ? const Color(0xff1B1920) : Colors.white;
  static Color get lightGray => dark ? const Color(0xff211F26) : const Color(0xffF7F8F8);



}