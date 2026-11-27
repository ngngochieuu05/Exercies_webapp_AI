import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../kit/common_widget/round_button.dart';
import 'pose_detector.dart';
import 'pose_models.dart';
import 'pose_painter.dart';
import 'pose_rule.dart';
import 'rep_counter.dart';

/// Gửi kết quả lên backend (POST /workouts) với exercise_id của dataset.
typedef WorkoutSubmit = Future<void> Function(
  String exerciseId,
  int reps,
  int sets,
  int durationSec,
);

class PoseScreen extends StatefulWidget {
  const PoseScreen({super.key, required this.rule, this.onSubmit});
  final PoseRule rule;
  final WorkoutSubmit? onSubmit;

  @override
  State<PoseScreen> createState() => _PoseScreenState();
}

class _PoseScreenState extends State<PoseScreen> {
  final _detector = PoseDetector();
  CameraController? _cam;
  late final RepCounter _counter = RepCounter(widget.rule);
  Detection? _det;
  int _w = 1, _h = 1, _sets = 0, _doneReps = 0;
  bool _busy = false;
  double _ms = 0; // thời gian xử lý mỗi khung (làm mượt), hiện trên HUD để đo hiệu năng
  String? _error;
  DateTime? _start;

  @override
  void initState() {
    super.initState();
    _init();
  }

  List<CameraDescription> _cams = [];
  int _camIdx = 0;
  bool _switching = false;

  bool get _front => _cams.isNotEmpty && _cams[_camIdx].lensDirection == CameraLensDirection.front;

  Future<void> _init() async {
    try {
      _cams = await availableCameras();
      _camIdx = _cams.indexWhere((c) => c.lensDirection == CameraLensDirection.back);
      if (_camIdx < 0) _camIdx = 0;
      await _detector.load();
      await _openCamera();
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  /// Mở camera `_cams[_camIdx]` (đóng camera hiện tại nếu có).
  Future<void> _openCamera() async {
    final old = _cam;
    _cam = null;
    if (mounted) setState(() {});
    try {
      await old?.stopImageStream();
    } catch (_) {}
    await old?.dispose();
    final cam = _cams[_camIdx];
    final ctrl = CameraController(
      cam,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    await ctrl.initialize();
    if (!mounted) {
      await ctrl.dispose();
      return;
    }
    _cam = ctrl;
    _start ??= DateTime.now();
    _det = null;
    _w = _h = 1;
    _counter.reset();
    await ctrl.startImageStream((img) => _onFrame(img, cam.sensorOrientation));
    if (mounted) setState(() {});
  }

  Future<void> _switchCamera() async {
    if (_switching || _cams.length < 2) return;
    _switching = true;
    try {
      _camIdx = (_camIdx + 1) % _cams.length;
      await _openCamera();
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      _switching = false;
    }
  }

  /// Tỉ lệ khung hiển thị (rộng/cao, dọc màn hình). `previewSize` có thể còn null lúc dựng đầu tiên
  /// (CameraValue.aspectRatio dùng `!` sẽ ném lỗi), nên tự kiểm tra và rơi về 3:4.
  double _previewAspect(CameraController cam) {
    if (_w > 1 && _h > 1) return _w / _h;
    final ps = cam.value.previewSize;
    if (ps != null && ps.width > 0 && ps.height > 0) return ps.height / ps.width;
    return 3 / 4;
  }

  Future<void> _onFrame(CameraImage img, int rotation) async {
    if (_busy) return; // bỏ frame khi đang suy luận
    _busy = true;
    final sw = Stopwatch()..start();
    try {
      final (det, w, h) = await _detector.detect(img, rotation);
      _ms = _ms == 0 ? sw.elapsedMilliseconds.toDouble() : _ms * 0.8 + sw.elapsedMilliseconds * 0.2;
      if (!mounted) return;
      setState(() {
        _det = det;
        _w = w;
        _h = h;
        if (det != null) _counter.update(det.keypoints);
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      _busy = false;
    }
  }

  void _endSet() => setState(() {
    if (_counter.reps == 0) return;
    _sets++;
    _doneReps += _counter.reps;
    _counter.reset();
  });

  Future<void> _submit() async {
    _endSet();
    final submit = widget.onSubmit;
    if (submit == null || _sets == 0) return;
    final secs = DateTime.now().difference(_start!).inSeconds;
    try {
      await submit(widget.rule.exerciseId, _doneReps, _sets, secs);
      if (!mounted) return;
      setState(() => _sets = _doneReps = 0);
      _start = DateTime.now();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.submitted)));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.submitFailed('$e'))));
      }
    }
  }

  @override
  void dispose() {
    _cam?.stopImageStream().catchError((_) {});
    _cam?.dispose();
    _detector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cam = _cam;
    final l = context.l10n;
    final rule = widget.rule;
    Widget body;
    if (_error != null) {
      body = Center(child: Text(l.poseError('$_error')));
    } else if (cam == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final cs = Theme.of(context).colorScheme;
      body = Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: _previewAspect(cam),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CameraPreview(cam),
                    CustomPaint(
                      painter: PosePainter(_det, _w.toDouble(), _h.toDouble(), mirror: _front),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(
                  '${l.poseHud(_counter.reps, _counter.badReps, _sets, '${_counter.angle?.round() ?? "-"}')}\n${_ms.round()} ms [pre ${_detector.msPre} / run ${_detector.msRun} / out ${_detector.msOut}] (~${_ms > 0 ? (1000 / _ms).toStringAsFixed(1) : "-"} FPS)',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(
                  height: 24,
                  child: Text(
                    _counter.formWarnings.join(' • '),
                    style: TextStyle(color: cs.error),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: _endSet,
                      child: Text(l.endSet),
                    ),
                    const SizedBox(width: 12),
                    // Màn này chạy trong theme của kit (không có FitColors) nên dùng RoundButton của kit.
                    SizedBox(
                      width: 190,
                      height: 44,
                      child: RoundButton(title: l.submitResult, onPressed: _submit),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(rule.displayLabel),
        actions: [
          if (_cams.length > 1)
            IconButton(
              icon: const Icon(Icons.cameraswitch_outlined),
              tooltip: l.poseSwitchCamera,
              onPressed: _switchCamera,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              rule.view == 'front'
                  ? l.poseCameraFront
                  : l.poseCameraSide,
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
