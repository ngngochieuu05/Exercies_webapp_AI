import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Ảnh đại diện tròn: ảnh người dùng chọn (file cục bộ) hoặc ảnh mặc định của kit.
class ProfileAvatar extends StatelessWidget {
  final String? path;
  final double size;
  const ProfileAvatar({super.key, this.path, this.size = 50});

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Image.asset("assets/kit/img/u2.png", width: size, height: size, fit: BoxFit.cover);
    return ClipOval(
      child: path == null
          ? fallback()
          : Image.file(File(path!), width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback()),
    );
  }
}
