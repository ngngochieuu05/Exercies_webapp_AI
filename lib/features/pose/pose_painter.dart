import 'package:material_ui/material_ui.dart';

import 'pose_models.dart';

/// Vẽ khung xương; toạ độ keypoint ở hệ ảnh upright (imageW x imageH), scale theo canvas.
class PosePainter extends CustomPainter {
  PosePainter(this.det, this.imageW, this.imageH, {this.minConf = 0.3});
  final Detection? det;
  final double imageW, imageH, minConf;

  @override
  void paint(Canvas canvas, Size size) {
    final d = det;
    if (d == null) return;
    final sx = size.width / imageW, sy = size.height / imageH;
    Offset p(Keypoint k) => Offset(k.x * sx, k.y * sy);
    final line = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 3;
    final dot = Paint()..color = Colors.redAccent;
    for (final (a, b) in kSkeleton) {
      if (d.keypoints[a].conf >= minConf && d.keypoints[b].conf >= minConf) {
        canvas.drawLine(p(d.keypoints[a]), p(d.keypoints[b]), line);
      }
    }
    for (final k in d.keypoints) {
      if (k.conf >= minConf) canvas.drawCircle(p(k), 4, dot);
    }
  }

  @override
  bool shouldRepaint(PosePainter old) => old.det != det;
}
