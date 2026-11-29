import 'dart:math';

import 'pose_models.dart';
import 'pose_rule.dart';

/// Góc (độ) tại đỉnh b của a-b-c.
double angleDeg(Keypoint a, Keypoint b, Keypoint c) {
  final v1x = a.x - b.x, v1y = a.y - b.y, v2x = c.x - b.x, v2y = c.y - b.y;
  final n = sqrt(v1x * v1x + v1y * v1y) * sqrt(v2x * v2x + v2y * v2y);
  if (n == 0) return 180;
  return acos(((v1x * v2x + v1y * v2y) / n).clamp(-1.0, 1.0)) * 180 / pi;
}

/// Đối xứng trái/phải theo COCO (lẻ = trái, chẵn = phải, từ khớp 5 trở đi).
int _mirror(int i) => i < 5 ? i : (i.isOdd ? i + 1 : i - 1);

class RepCounter {
  RepCounter(this.rule);
  final PoseRule rule;

  /// Khớp dưới ngưỡng này coi như không thấy (YOLO hay "đoán" khớp bị che với conf thấp).
  static const minConf = 0.4;
  /// EMA làm mượt góc: 0.5 ~ trễ 1-2 khung, đủ dập rung vài độ.
  static const _alpha = 0.5;
  /// Một rep (down -> up) ngắn hơn mức này là nhiễu, không tính.
  static const minRepMs = 300;
  /// Số khung vi phạm form trong 1 rep mới tính là rep xấu (tránh 1 khung nhiễu).
  static const _badFrames = 3;

  int reps = 0, badReps = 0;
  bool isDown = false;
  double? angle; // góc đã làm mượt
  List<String> formWarnings = [];
  int _side = 0, _bad = 0, _downAtMs = 0;

  /// Chọn bên (triplet) nhìn rõ hơn, nhưng dính bên cũ trừ khi bên kia hơn rõ rệt: tránh nhảy góc giữa 2 bên.
  /// Trả về (chỉ số bên, conf) hoặc null nếu cả hai đều dưới minConf.
  (int, double)? _pickSide(List<Keypoint> kp) {
    double conf(int s) {
      final (a, b, c) = rule.triplets[s];
      return min(kp[a].conf, min(kp[b].conf, kp[c].conf));
    }

    var best = -1;
    var bestConf = 0.0;
    for (var s = 0; s < rule.triplets.length; s++) {
      final c = conf(s);
      if (c > bestConf) {
        bestConf = c;
        best = s;
      }
    }
    if (best < 0 || bestConf < minConf) return null;
    final cur = _side < rule.triplets.length ? conf(_side) : 0.0;
    if (cur >= minConf && bestConf - cur < 0.15) return (_side, cur);
    return (best, bestConf);
  }

  /// Trả về true nếu vừa hoàn thành 1 rep. [nowMs] chỉ để test.
  bool update(List<Keypoint> kp, {int? nowMs}) {
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final pick = _pickSide(kp);
    if (pick == null) {
      // Mất khớp: giữ nguyên trạng thái (không đếm, không reset), chỉ bỏ cảnh báo.
      formWarnings = [];
      return false;
    }
    final (side, _) = pick;
    final (a, b, c) = rule.triplets[side];
    final raw = angleDeg(kp[a], kp[b], kp[c]);
    angle = side != _side || angle == null ? raw : angle! + _alpha * (raw - angle!);
    _side = side;
    final ang = angle!;
    var done = false;
    final goDown = rule.downBelow ? ang < rule.downThreshold : ang > rule.downThreshold;
    final goUp = rule.downBelow ? ang > rule.upThreshold : ang < rule.upThreshold;
    if (!isDown && goDown) {
      isDown = true;
      _downAtMs = now;
    } else if (isDown && goUp) {
      isDown = false;
      if (now - _downAtMs >= minRepMs) {
        reps++;
        if (_bad >= _badFrames) badReps++;
        done = true;
      }
      _bad = 0;
    }
    formWarnings = [];
    var violated = false;
    for (final ck in rule.checks) {
      if (ck.phase == 'down' && !isDown || ck.phase == 'up' && isDown) continue;
      // Kiểm tra form dùng cùng bên với góc chính.
      final (ca, cb, cc) = ck.triplet;
      final t = side == 0 ? [ca, cb, cc] : [_mirror(ca), _mirror(cb), _mirror(cc)];
      if (t.any((i) => kp[i].conf < minConf)) continue;
      final x = angleDeg(kp[t[0]], kp[t[1]], kp[t[2]]);
      if (x < ck.min || x > ck.max) {
        formWarnings.add(ck.message);
        violated = true;
      }
    }
    if (violated) _bad++;
    return done;
  }

  void reset() {
    reps = badReps = _bad = _side = 0;
    isDown = false;
    angle = null;
    formWarnings = [];
  }
}
