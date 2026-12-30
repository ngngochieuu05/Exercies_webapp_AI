import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/controllers/progress_photo_controller.dart';
import 'package:exercies_app_vlm/models/progress_photo_store.dart' show ProgressPhoto;
import 'package:material_ui/material_ui.dart';

import '../common/colo_extension.dart';
import '../widgets/round_button.dart';
import 'photo_progress_view.dart';

/// Kết quả so sánh hai ảnh: ảnh cạnh nhau và chênh lệch số đo thật tại thời điểm chụp.
class ResultView extends StatefulWidget {
  final ProgressPhoto before, after;
  const ResultView({super.key, required this.before, required this.after});

  @override
  State<ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends State<ResultView> {
  int _tab = 0;

  Widget _tabButton(String text, int i) => Expanded(
        child: InkWell(
          onTap: () => setState(() => _tab = i),
          borderRadius: BorderRadius.circular(30),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: _tab == i ? LinearGradient(colors: TColor.primaryG) : null,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(text, style: TextStyle(color: _tab == i ? Colors.white : TColor.gray, fontSize: 16, fontWeight: FontWeight.w500)),
          ),
        ),
      );

  Widget _dates() => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(fmtPhotoDate(widget.before.takenAt), style: TextStyle(color: TColor.gray, fontSize: 16, fontWeight: FontWeight.w700)),
        Text(fmtPhotoDate(widget.after.takenAt), style: TextStyle(color: TColor.gray, fontSize: 16, fontWeight: FontWeight.w700)),
      ]);

  Widget _photos() => Column(children: [
        _dates(),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: AspectRatio(aspectRatio: 3 / 4, child: PhotoTile(photo: widget.before))),
          const SizedBox(width: 15),
          Expanded(child: AspectRatio(aspectRatio: 3 / 4, child: PhotoTile(photo: widget.after))),
        ]),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(photoAngleLabel(context, widget.before.angle), style: TextStyle(color: TColor.gray, fontSize: 12)),
          Text(photoAngleLabel(context, widget.after.angle), style: TextStyle(color: TColor.gray, fontSize: 12)),
        ]),
      ]);

  Widget _metric(String title, PhotoMetricDiff m, String unit) {
    final a = m.before, b = m.after;
    final l = context.l10n;
    String f(double? x) => x == null ? '-' : '${x.toStringAsFixed(1)}${unit.isEmpty ? '' : ' $unit'}';
    String diff = l.ppNoData;
    Color color = TColor.gray;
    if (a != null && b != null) {
      final d = m.diff!;
      diff = '${d > 0 ? '+' : ''}${d.toStringAsFixed(1)}${unit.isEmpty ? '' : ' $unit'}';
      color = d == 0 ? TColor.gray : (d < 0 ? const Color(0xFF6DD570) : Colors.redAccent);
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(15)),
      child: Column(children: [
        Text(title, style: TextStyle(color: TColor.gray, fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(f(a), style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w600)),
          Text(diff, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700)),
          Text(f(b), style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }

  Widget _stats() {
    final l = context.l10n;
    final a = widget.before, b = widget.after;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _dates(),
      const SizedBox(height: 12),
      Text('${l.ppMetrics} - ${l.ppDifference}', style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      _metric(l.ppWeight, ProgressPhotoController.weightDiff(a, b), 'kg'),
      _metric(l.ppBmi, ProgressPhotoController.bmiDiff(a, b), ''),
      _metric(l.ppBodyFat.split(' - ').first, ProgressPhotoController.bodyFatDiff(a, b), '%'),
      _metric(l.ppHeight, ProgressPhotoController.heightDiff(a, b), 'cm'),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: TColor.black),
        title: Text(l.kitPhotoResult, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      backgroundColor: TColor.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            height: 55,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(30)),
            child: Row(children: [_tabButton(l.kitPhotoPhoto, 0), _tabButton(l.kitPhotoStatistic, 1)]),
          ),
          const SizedBox(height: 20),
          _tab == 0 ? _photos() : _stats(),
          const SizedBox(height: 20),
          RoundButton(title: l.kitPhotoBackHome, onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst)),
          const SizedBox(height: 15),
        ]),
      ),
    );
  }
}
