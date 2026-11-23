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

class RepCounter {
  RepCounter(this.rule);
  final PoseRule rule;
  int reps = 0, badReps = 0;
  bool isDown = false;
  double? angle;
  List<String> formWarnings = [];
  bool _repBad = false;

  double? _angle(List<Keypoint> kp, Triplet t, double minConf) {
    final (a, b, c) = t;
    final conf = min(kp[a].conf, min(kp[b].conf, kp[c].conf));
    return conf >= minConf ? angleDeg(kp[a], kp[b], kp[c]) : null;
  }

  /// Trả về true nếu vừa hoàn thành 1 rep.
  bool update(List<Keypoint> kp, {double minConf = 0.3}) {
    double? best;
    var bestConf = 0.0;
    for (final (a, b, c) in rule.triplets) {
      final conf = min(kp[a].conf, min(kp[b].conf, kp[c].conf));
      if (conf >= minConf && conf > bestConf) {
        bestConf = conf;
        best = angleDeg(kp[a], kp[b], kp[c]);
      }
    }
    angle = best;
    if (best == null) {
      formWarnings = [];
      return false;
    }
    var done = false;
    final goDown = rule.downBelow
        ? best < rule.downThreshold
        : best > rule.downThreshold;
    final goUp = rule.downBelow
        ? best > rule.upThreshold
        : best < rule.upThreshold;
    if (!isDown && goDown) {
      isDown = true;
    } else if (isDown && goUp) {
      isDown = false;
      reps++;
      if (_repBad) badReps++;
      _repBad = false;
      done = true;
    }
    formWarnings = [];
    for (final c in rule.checks) {
      if (c.phase == 'down' && !isDown || c.phase == 'up' && isDown) continue;
      final a = _angle(kp, c.triplet, minConf);
      if (a != null && (a < c.min || a > c.max)) {
        formWarnings.add(c.message);
        _repBad = true;
      }
    }
    return done;
  }

  void reset() {
    reps = badReps = 0;
    isDown = _repBad = false;
    angle = null;
    formWarnings = [];
  }
}
