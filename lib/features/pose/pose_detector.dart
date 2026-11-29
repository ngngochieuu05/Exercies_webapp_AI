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
      _session = await OnnxRuntime().createSessionFromAsset(
        asset,
        options: OrtSessionOptions(intraOpNumThreads: 4),
      );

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

/// YUV420 -> RGB, xoay [rotation] độ (theo chiều kim đồng hồ) -> letterbox kInputSize -> CHW float 0..1.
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
  // Vùng có ảnh trong ô letterbox; chỉ lặp trong vùng này.
  final x0 = lb.padX.ceil(), x1 = (kInputSize - lb.padX).floor();
  final y0 = lb.padY.ceil(), y1 = (kInputSize - lb.padY).floor();
  final pxs = Int32List(kInputSize);
  for (var X = x0; X < x1; X++) {
    pxs[X] = ((X - lb.padX) / lb.scale).floor().clamp(0, uw - 1);
  }
  const k = 1 / 255;
  for (var Y = y0; Y < y1; Y++) {
    final py = ((Y - lb.padY) / lb.scale).floor().clamp(0, uh - 1);
    final row = Y * kInputSize;
    for (var X = x0; X < x1; X++) {
      final px = pxs[X];
      final int rx, ry;
      switch (rotation) {
        case 90:
          rx = py;
          ry = h - 1 - px;
        case 180:
          rx = w - 1 - px;
          ry = h - 1 - py;
        case 270:
          rx = w - 1 - py;
          ry = px;
        default:
          rx = px;
          ry = py;
      }
      final yy = y[ry * yStride + rx];
      final uvi = (ry >> 1) * uvStride + (rx >> 1) * uvPixStride;
      final uu = u[uvi] - 128, vv = v[uvi] - 128;
      final i = row + X;
      // Hệ số BT.601 fixed-point (/256), tránh double + clamp num.
      out[i] = (yy + ((359 * vv) >> 8)).clamp(0, 255) * k;
      out[n + i] = (yy - ((88 * uu + 183 * vv) >> 8)).clamp(0, 255) * k;
      out[2 * n + i] = (yy + ((454 * uu) >> 8)).clamp(0, 255) * k;
    }
  }
  return out;
}
