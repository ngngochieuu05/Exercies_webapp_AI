import 'dart:async';

import 'package:flutter/foundation.dart';

/// Đếm ngược theo giây (nghỉ giữa hiệp / thời gian tập). UI nghe qua ChangeNotifier.
class Countdown extends ChangeNotifier {
  int total, remaining;
  Timer? _timer;
  Countdown(this.total) : remaining = total;

  bool get running => _timer != null;
  bool get finished => remaining == 0;
  double get progress => total == 0 ? 0 : 1 - remaining / total;

  void start() {
    if (running) return;
    if (finished) remaining = total;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void reset([int? seconds]) {
    _timer?.cancel();
    _timer = null;
    total = seconds ?? total;
    remaining = total;
    notifyListeners();
  }

  /// Một giây trôi qua; tự dừng ở 0.
  @visibleForTesting
  void tick() {
    if (remaining > 0) remaining--;
    if (remaining == 0) {
      _timer?.cancel();
      _timer = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

String mmss(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
