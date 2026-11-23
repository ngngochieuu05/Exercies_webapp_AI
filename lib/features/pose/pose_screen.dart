import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../ui/ui.dart';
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
  String? _error;
  DateTime? _start;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final cams = await availableCameras();
      final cam = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );
      final ctrl = CameraController(
        cam,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await Future.wait([_detector.load(), ctrl.initialize()]);
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      _cam = ctrl;
      _start = DateTime.now();
      await ctrl.startImageStream(
        (img) => _onFrame(img, cam.sensorOrientation),
      );
      setState(() {});
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _onFrame(CameraImage img, int rotation) async {
    if (_busy) return; // bỏ frame khi đang suy luận
    _busy = true;
    try {
      final (det, w, h) = await _detector.detect(img, rotation);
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
                aspectRatio: _w == 1 ? 1 / cam.value.aspectRatio : _w / _h,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CameraPreview(cam),
                    CustomPaint(
                      painter: PosePainter(_det, _w.toDouble(), _h.toDouble()),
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
                  l.poseHud(_counter.reps, _counter.badReps, _sets, '${_counter.angle?.round() ?? "-"}'),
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
                    GradientButton(
                      onPressed: _submit,
                      icon: Icons.send,
                      child: Text(l.submitResult),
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
      appBar: AppBar(title: Text(rule.displayLabel)),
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
