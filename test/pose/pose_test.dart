import 'dart:typed_data';

import 'package:exercies_app_vlm/features/pose/pose_detector.dart';
import 'package:exercies_app_vlm/features/pose/pose_models.dart';
import 'package:exercies_app_vlm/features/pose/pose_rule.dart';
import 'package:exercies_app_vlm/features/pose/rep_counter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('angleDeg', () {
    expect(angleDeg(const Keypoint(1, 0, 1), const Keypoint(0, 0, 1), const Keypoint(0, 1, 1)), closeTo(90, 1e-6));
    expect(angleDeg(const Keypoint(-1, 0, 1), const Keypoint(0, 0, 1), const Keypoint(1, 0, 1)), closeTo(180, 1e-6));
  });

  const fixture = {
    'version': 1,
    'rules': [
      {
        'exercise_id': '0001',
        'label': 'Squat',
        'view': 'side',
        'primary': {
          'name': 'knee',
          'triplets': [[11, 13, 15], [12, 14, 16]],
          'down': 'below',
          'down_threshold': 100,
          'up_threshold': 160
        },
        'checks': [
          {'name': 'back', 'triplet': [5, 11, 13], 'min': 150, 'max': 180, 'phase': 'down', 'message_vi': 'Giữ lưng thẳng'}
        ],
        'tips_vi': ['t'],
        'steps_vi': ['s1', 's2'],
        'verified': false
      },
      {
        'exercise_id': '0002',
        'label': 'Inv',
        'view': 'front',
        'primary': {'name': 'x', 'triplets': [[11, 13, 15]], 'down': 'above', 'down_threshold': 150, 'up_threshold': 100}
      }
    ]
  };
  final rules = PoseRule.parse(fixture);

  // hông (0,-1), gối (0,0), cổ chân (x,y): (0,1)=180 độ, (1,-1)=45 độ.
  List<Keypoint> k(double x, double y, {double conf = 0.9, Keypoint? shoulder}) {
    final kp = List.filled(17, const Keypoint(0, 0, 0));
    kp[11] = Keypoint(0, -1, conf);
    kp[13] = Keypoint(0, 0, conf);
    kp[15] = Keypoint(x, y, conf);
    if (shoulder != null) kp[5] = shoulder;
    return kp;
  }

  test('parse luật', () {
    expect(rules.length, 2);
    expect(rules[0].triplets, [(11, 13, 15), (12, 14, 16)]);
    expect(rules[0].downBelow, true);
    expect(rules[0].checks.single.message, 'Giữ lưng thẳng');
    expect(rules[0].stepsVi, ['s1', 's2']);
    expect(rules[1].downBelow, false);
    expect(rules[1].checks, isEmpty);
  });

  test('rep counter "below" đếm 1 rep sau down->up', () {
    final c = RepCounter(rules[0]);
    expect(c.update(k(0, 1)), false);
    c.update(k(1, 0.5)); // ~116 độ: chưa < 100
    expect(c.isDown, false);
    c.update(k(1, -1)); // 45 độ -> down
    expect(c.isDown, true);
    expect(c.update(k(0, 1)), true);
    expect(c.reps, 1);
    expect(c.badReps, 0);
  });

  test('rep counter "above" ngược chiều', () {
    final c = RepCounter(rules[1]);
    c.update(k(1, -1)); // 45 độ: chưa down
    expect(c.isDown, false);
    c.update(k(0, 1)); // 180 -> down
    expect(c.isDown, true);
    expect(c.update(k(1, -1)), true);
    expect(c.reps, 1);
  });

  test('check form: cảnh báo trong pha down và đếm badReps', () {
    final c = RepCounter(rules[0]);
    final bad = k(1, -1, shoulder: const Keypoint(1, -1, 0.9)); // vai-hông-gối ~45 độ < 150
    c.update(k(0, 1, shoulder: const Keypoint(1, -1, 0.9))); // pha up: bỏ qua check
    expect(c.formWarnings, isEmpty);
    c.update(bad);
    expect(c.formWarnings, ['Giữ lưng thẳng']);
    expect(c.update(k(0, 1)), true);
    expect(c.badReps, 1);
    c.reset();
    expect(c.badReps, 0);
  });

  test('chọn bên có độ tin cậy cao hơn', () {
    final kp = k(0, 1, conf: 0.4); // bên trái 180 độ, conf 0.4
    kp[12] = const Keypoint(0, -1, 0.9);
    kp[14] = const Keypoint(0, 0, 0.9);
    kp[16] = const Keypoint(1, 0, 0.9); // bên phải 90 độ, conf 0.9
    final c = RepCounter(rules[0]);
    c.update(kp);
    expect(c.angle, closeTo(90, 1e-6));
  });

  test('rep counter bỏ qua keypoint conf thấp', () {
    final c = RepCounter(rules[0]);
    c.update(List.filled(17, const Keypoint(0, 0, 0.1)));
    expect(c.angle, isNull);
  });

  test('nms loại box chồng lấp', () {
    const kp = <Keypoint>[];
    final r = nms(const [
      Detection(0, 0, 10, 10, 0.9, kp),
      Detection(1, 1, 10, 10, 0.8, kp),
      Detection(50, 50, 60, 60, 0.7, kp),
    ]);
    expect(r.map((d) => d.score), [0.9, 0.7]);
  });

  test('decodeOutput giải mã tensor giả + undo letterbox', () {
    final out = Float32List(56 * kNumAnchors);
    const i = 5;
    void set(int a, double v) => out[a * kNumAnchors + i] = v;
    // ảnh upright 480x640 -> scale 1, padX 80, padY 0
    set(0, 320); set(1, 320); set(2, 100); set(3, 200); set(4, 0.95);
    set(5, 400); set(6, 100); set(7, 0.8); // keypoint 0
    final dets = decodeOutput(out, Letterbox(480, 640));
    expect(dets.length, 1);
    expect(dets[0].left, closeTo(190, 1e-3)); // 320-50-80
    expect(dets[0].bottom, closeTo(420, 1e-3));
    expect(dets[0].keypoints[0].x, closeTo(320, 1e-3));
    expect(dets[0].keypoints[0].conf, closeTo(0.8, 1e-6));
    // conf thấp bị loại
    expect(decodeOutput(Float32List(56 * kNumAnchors), Letterbox(480, 640)), isEmpty);
  });

  test('yuvToLetterboxCHW: kích thước và padding', () {
    final y = Uint8List(4 * 2)..fillRange(0, 8, 255);
    final u = Uint8List(2)..fillRange(0, 2, 128);
    final out = yuvToLetterboxCHW(y, u, u, 4, 2, 4, 2, 1, 0);
    expect(out.length, 3 * kInputSize * kInputSize);
    expect(out[0], closeTo(114 / 255, 1e-6)); // góc trên là padding
    expect(out[kInputSize * 320 + 320], closeTo(1, 1e-6)); // giữa ảnh trắng
  });
}
