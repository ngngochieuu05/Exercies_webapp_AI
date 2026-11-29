import 'dart:math';

/// Model xuất 320x320 (4x nhanh hơn 640 trên CPU, keypoint lệch vài px): output [1,56,2100].
const int kInputSize = 320;
const int kNumAnchors = 2100; // (320/8)^2 + (320/16)^2 + (320/32)^2
const int kNumKeypoints = 17;

/// Cặp keypoint COCO nối thành khung xương.
const List<(int, int)> kSkeleton = [
  (0, 1),
  (0, 2),
  (1, 3),
  (2, 4),
  (5, 6),
  (5, 7),
  (7, 9),
  (6, 8),
  (8, 10),
  (5, 11),
  (6, 12),
  (11, 12),
  (11, 13),
  (13, 15),
  (12, 14),
  (14, 16),
];

class Keypoint {
  const Keypoint(this.x, this.y, this.conf);
  final double x, y, conf;
}

class Detection {
  const Detection(
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.score,
    this.keypoints,
  );
  final double left, top, right, bottom, score;
  final List<Keypoint> keypoints;
}

/// Tham số letterbox: ảnh (w,h) upright -> kInputSize^2.
class Letterbox {
  Letterbox(int w, int h)
    : scale = kInputSize / max(w, h),
      padX = (kInputSize - w * kInputSize / max(w, h)) / 2,
      padY = (kInputSize - h * kInputSize / max(w, h)) / 2;
  final double scale, padX, padY;
}

double iou(Detection a, Detection b) {
  final iw = min(a.right, b.right) - max(a.left, b.left);
  final ih = min(a.bottom, b.bottom) - max(a.top, b.top);
  if (iw <= 0 || ih <= 0) return 0;
  final inter = iw * ih;
  final ua =
      (a.right - a.left) * (a.bottom - a.top) +
      (b.right - b.left) * (b.bottom - b.top) -
      inter;
  return ua <= 0 ? 0 : inter / ua;
}

List<Detection> nms(List<Detection> dets, {double iouThr = 0.7}) {
  final sorted = [...dets]..sort((a, b) => b.score.compareTo(a.score));
  final keep = <Detection>[];
  for (final d in sorted) {
    if (keep.every((k) => iou(k, d) <= iouThr)) keep.add(d);
  }
  return keep;
}

/// Giải mã output [1,56,2100] (flat, attribute-major) về toạ độ ảnh upright gốc.
List<Detection> decodeOutput(
  List<num> out,
  Letterbox lb, {
  double conf = 0.5,
  double iouThr = 0.7,
}) {
  double v(int attr, int i) => out[attr * kNumAnchors + i].toDouble();
  double ux(double x) => (x - lb.padX) / lb.scale;
  double uy(double y) => (y - lb.padY) / lb.scale;
  final dets = <Detection>[];
  for (var i = 0; i < kNumAnchors; i++) {
    final s = v(4, i);
    if (s < conf) continue;
    final cx = v(0, i), cy = v(1, i), w = v(2, i), h = v(3, i);
    dets.add(
      Detection(
        ux(cx - w / 2),
        uy(cy - h / 2),
        ux(cx + w / 2),
        uy(cy + h / 2),
        s,
        [
          for (var k = 0; k < kNumKeypoints; k++)
            Keypoint(ux(v(5 + k * 3, i)), uy(v(6 + k * 3, i)), v(7 + k * 3, i)),
        ],
      ),
    );
  }
  return nms(dets, iouThr: iouThr);
}
