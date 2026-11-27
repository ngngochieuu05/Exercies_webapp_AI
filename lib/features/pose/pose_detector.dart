import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';

import 'pose_models.dart';

class PoseDetector {
  OrtSession? _session;
  static const asset = 'assets/models/yolov8n-pose.onnx';

  /// Thời gian (ms) của lần detect gần nhất theo từng bước: tiền xử lý, chạy model, đọc kết quả + giải mã. Để đo hiệu năng.
  int msPre = 0, msRun = 0, msOut = 0;

  Future<void> load() async =>
      _session = await OnnxRuntime().createSessionFromAsset(asset);

  Future<void> close() async => _session?.close();

  /// Trả về (người có score cao nhất hoặc null, rộng, cao ảnh upright).
  Future<(Detection?, int, int)> detect(CameraImage img, int rotation) async {
    final y = img.planes[0], u = img.planes[1], v = img.planes[2].bytes;
    final yb = y.bytes, ub = u.bytes;
    final w = img.width,
        h = img.height,
        ys = y.bytesPerRow,
        uvs = u.bytesPerRow,
        uvp = u.bytesPerPixel ?? 1;
    final sw = Stopwatch()..start();
    final input = await Isolate.run(
      () => yuvToLetterboxCHW(yb, ub, v, w, h, ys, uvs, uvp, rotation),
    );
    final (uw, uh) = rotation % 180 == 0 ? (w, h) : (h, w);
    final tensor = await OrtValue.fromList(input, [
      1,
      3,
      kInputSize,
      kInputSize,
    ]);
    msPre = sw.elapsedMilliseconds;
    sw.reset();
    final outs = await _session!.run({'images': tensor});
    msRun = sw.elapsedMilliseconds;
    sw.reset();
    final raw = await outs.values.first.asFlattenedList();
    await tensor.dispose();
    for (final o in outs.values) {
      await o.dispose();
    }
    final dets = decodeOutput(raw.cast<num>(), Letterbox(uw, uh));
    msOut = sw.elapsedMilliseconds;
    return (dets.isEmpty ? null : dets.first, uw, uh);
  }
}

/// YUV420 -> RGB, xoay [rotation] độ (theo chiều kim đồng hồ) -> letterbox 640 -> CHW float 0..1.
/// shortcut: lấy mẫu nearest-neighbor, đủ cho pose; nâng lên bilinear nếu keypoint rung.
Float32List yuvToLetterboxCHW(
  Uint8List y,
  Uint8List u,
  Uint8List v,
  int w,
  int h,
  int yStride,
  int uvStride,
  int uvPixStride,
  int rotation,
) {
  final uw = rotation % 180 == 0 ? w : h, uh = rotation % 180 == 0 ? h : w;
  final lb = Letterbox(uw, uh);
  const n = kInputSize * kInputSize;
  final out = Float32List(3 * n)..fillRange(0, 3 * n, 114 / 255);
  for (var Y = 0; Y < kInputSize; Y++) {
    final py = ((Y - lb.padY) / lb.scale).floor();
    if (py < 0 || py >= uh) continue;
    for (var X = 0; X < kInputSize; X++) {
      final px = ((X - lb.padX) / lb.scale).floor();
      if (px < 0 || px >= uw) continue;
      final (rx, ry) = switch (rotation) {
        90 => (py, h - 1 - px),
        180 => (w - 1 - px, h - 1 - py),
        270 => (w - 1 - py, px),
        _ => (px, py),
      };
      final yy = y[ry * yStride + rx].toDouble();
      final uvi = (ry >> 1) * uvStride + (rx >> 1) * uvPixStride;
      final uu = u[uvi] - 128, vv = v[uvi] - 128;
      final i = Y * kInputSize + X;
      out[i] = (yy + 1.402 * vv).clamp(0, 255) / 255;
      out[n + i] = (yy - 0.344136 * uu - 0.714136 * vv).clamp(0, 255) / 255;
      out[2 * n + i] = (yy + 1.772 * uu).clamp(0, 255) / 255;
    }
  }
  return out;
}
