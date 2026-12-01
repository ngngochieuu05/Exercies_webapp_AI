import 'dart:io';

import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/data/progress_photo_store.dart';
import 'package:exercies_app_vlm/data/session.dart';
import 'package:exercies_app_vlm/data/user_profile.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/round_button.dart';
import 'comparison_view.dart';

String fmtPhotoDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String photoAngleLabel(BuildContext context, String angle) {
  final l = context.l10n;
  return switch (angle) {
    'back' => l.kitPhotoBack,
    'left' => l.kitPhotoLeft,
    'right' => l.kitPhotoRight,
    _ => l.kitPhotoFront,
  };
}

/// Ảnh vuông từ file trên máy; thiếu file thì hiện ô xám.
class PhotoTile extends StatelessWidget {
  final ProgressPhoto photo;
  final double? size;
  final VoidCallback? onTap;
  const PhotoTile({super.key, required this.photo, this.size, this.onTap});

  @override
  Widget build(BuildContext context) {
    final path = photo.localPath;
    final ok = path != null && File(path).existsSync();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(10)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: ok
              ? Image.file(File(path), fit: BoxFit.cover, cacheWidth: 400)
              : Icon(LucideIcons.imageOff, color: TColor.gray),
        ),
      ),
    );
  }
}

class PhotoProgressView extends StatefulWidget {
  const PhotoProgressView({super.key});

  @override
  State<PhotoProgressView> createState() => _PhotoProgressViewState();
}

class _PhotoProgressViewState extends State<PhotoProgressView> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    ProgressPhotoStore.load().whenComplete(() {
      if (mounted) setState(() => _loading = false);
    });
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _capture() async {
    final l = context.l10n;
    XFile? shot;
    try {
      shot = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);
    } catch (e) {
      debugPrint('Mở máy ảnh thất bại: $e');
      if (mounted) _snack(l.ppCameraFailed);
      return;
    }
    if (shot == null || !mounted) return;
    final taken = DateTime.now();
    final result = await showModalBottomSheet<_CaptureResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TColor.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _CaptureSheet(path: shot!.path, takenAt: taken),
    );
    if (result == null) {
      File(shot.path).delete().ignore();
      return;
    }
    try {
      final synced = await ProgressPhotoStore.add(
        sourcePath: shot.path,
        angle: result.angle,
        takenAt: taken,
        weightKg: result.weightKg,
        heightCm: result.heightCm,
        bodyFatPct: result.bodyFatPct,
      );
      if (mounted) _snack(synced ? l.ppSaved : l.ppSavedLocal);
    } catch (e) {
      debugPrint('Lưu ảnh tiến trình thất bại: $e');
      if (mounted) _snack(l.ppSaveFailed);
    }
  }

  void _openDetail(ProgressPhoto p) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoDetailView(photo: p)));
  }

  /// Nhóm theo ngày chụp, mới nhất trước.
  List<MapEntry<DateTime, List<ProgressPhoto>>> _groups(List<ProgressPhoto> all) {
    final m = <DateTime, List<ProgressPhoto>>{};
    for (final p in all) {
      m.putIfAbsent(DateTime(p.takenAt.year, p.takenAt.month, p.takenAt.day), () => []).add(p);
    }
    return m.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final media = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        leadingWidth: 0,
        leading: const SizedBox(),
        title: Text(l.kitPhotoTitle, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      backgroundColor: TColor.white,
      body: ValueListenableBuilder<List<ProgressPhoto>>(
        valueListenable: ProgressPhotoStore.photos,
        builder: (context, all, _) {
          final groups = _groups(all);
          return ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              if (Session.isGuest)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Text(l.ppGuestNote, style: TextStyle(color: TColor.gray, fontSize: 12)),
                ),
              if (all.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  child: Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: const Color(0xffFFE5E5), borderRadius: BorderRadius.circular(20)),
                    child: Row(children: [
                      Container(
                        decoration: BoxDecoration(color: TColor.white, borderRadius: BorderRadius.circular(30)),
                        width: 50,
                        height: 50,
                        alignment: Alignment.center,
                        child: Icon(LucideIcons.calendarClock, color: Colors.red, size: 24),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.kitPhotoReminder, style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.w500)),
                          Text(
                            l.ppNextOn(fmtPhotoDate(all.first.takenAt.add(const Duration(days: 30)))),
                            style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                child: Container(
                  width: double.maxFinite,
                  padding: const EdgeInsets.all(20),
                  height: media.width * 0.4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [TColor.primaryColor2.withValues(alpha: 0.4), TColor.primaryColor1.withValues(alpha: 0.4)]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(
                      child: Text(l.kitPhotoTrack, style: TextStyle(color: TColor.black, fontSize: 12)),
                    ),
                    Image.asset("assets/kit/img/progress_each_photo.png", width: media.width * 0.35),
                  ]),
                ),
              ),
              SizedBox(height: media.width * 0.05),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: TColor.primaryColor2.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(15)),
                child: Row(children: [
                  Expanded(
                    child: Text(l.kitPhotoCompareMy,
                        style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 100,
                    height: 25,
                    child: RoundButton(
                      title: l.kitPhotoCompare,
                      type: RoundButtonType.bgGradient,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      onPressed: () {
                        if (all.length < 2) return _snack(l.ppNeedTwo);
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ComparisonView()));
                      },
                    ),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                child: Text(l.kitPhotoGallery, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              if (_loading && all.isEmpty)
                const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator()))
              else if (all.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                  child: Text(l.ppEmpty, textAlign: TextAlign.center, style: TextStyle(color: TColor.gray, fontSize: 14)),
                )
              else
                for (final g in groups)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(fmtPhotoDate(g.key), style: TextStyle(color: TColor.gray, fontSize: 12)),
                      ),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: g.value.length,
                          itemBuilder: (context, i) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: PhotoTile(photo: g.value[i], size: 100, onTap: () => _openDetail(g.value[i])),
                          ),
                        ),
                      ),
                    ]),
                  ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _capture,
        tooltip: l.ppSaveTitle,
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: const CircleBorder(),
        child: Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: TColor.secondaryG),
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
          ),
          alignment: Alignment.center,
          child: const Icon(LucideIcons.camera, size: 22, color: Colors.white),
        ),
      ),
    );
  }
}

class _CaptureResult {
  final String angle;
  final double? weightKg, heightCm, bodyFatPct;
  const _CaptureResult(this.angle, this.weightKg, this.heightCm, this.bodyFatPct);
}

/// Xác nhận ảnh vừa chụp: chọn góc, kiểm tra/sửa số đo (điền sẵn từ hồ sơ), tỉ lệ mỡ tùy chọn.
class _CaptureSheet extends StatefulWidget {
  final String path;
  final DateTime takenAt;
  const _CaptureSheet({required this.path, required this.takenAt});

  @override
  State<_CaptureSheet> createState() => _CaptureSheetState();
}

class _CaptureSheetState extends State<_CaptureSheet> {
  late final TextEditingController _w, _h, _bf;
  String _angle = 'front';

  @override
  void initState() {
    super.initState();
    final p = ProfileStore.profile.value;
    final last = ProgressPhotoStore.photos.value.where((e) => e.bodyFatPct != null).firstOrNull;
    String fmt(double? v) => v == null ? '' : (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1));
    _w = TextEditingController(text: fmt(p.weightKg));
    _h = TextEditingController(text: fmt(p.heightCm));
    _bf = TextEditingController(text: fmt(last?.bodyFatPct));
  }

  @override
  void dispose() {
    _w.dispose();
    _h.dispose();
    _bf.dispose();
    super.dispose();
  }

  double? _num(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _save() {
    final l = context.l10n;
    final w = _num(_w), h = _num(_h), bf = _num(_bf);
    String? err;
    if (_w.text.trim().isNotEmpty && (w == null || w < 20 || w > 400)) {
      err = l.ppInvalidWeight;
    } else if (_h.text.trim().isNotEmpty && (h == null || h < 50 || h > 250)) {
      err = l.ppInvalidHeight;
    } else if (_bf.text.trim().isNotEmpty && (bf == null || bf < 1 || bf > 70)) {
      err = l.ppInvalidBodyFat;
    }
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.pop(context, _CaptureResult(_angle, w, h, bf));
  }

  Widget _field(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(color: TColor.black),
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.ppSaveTitle, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(fmtPhotoDate(widget.takenAt), style: TextStyle(color: TColor.gray, fontSize: 12)),
            const SizedBox(height: 12),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(widget.path), height: 180, fit: BoxFit.cover, cacheHeight: 540),
              ),
            ),
            const SizedBox(height: 12),
            Text(l.ppAngle, style: TextStyle(color: TColor.gray, fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, children: [
              for (final a in progressAngles)
                ChoiceChip(
                  label: Text(photoAngleLabel(context, a)),
                  selected: _angle == a,
                  onSelected: (_) => setState(() => _angle = a),
                ),
            ]),
            _field(_w, l.ppWeight),
            _field(_h, l.ppHeight),
            _field(_bf, l.ppBodyFat),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(l.ppCancel))),
              const SizedBox(width: 12),
              Expanded(child: FilledButton(onPressed: _save, child: Text(l.ppSave))),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Xem một ảnh cùng số đo lúc chụp, và xóa ảnh.
class PhotoDetailView extends StatelessWidget {
  final ProgressPhoto photo;
  const PhotoDetailView({super.key, required this.photo});

  Future<void> _delete(BuildContext context) async {
    final l = context.l10n;
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.ppDelete),
        content: Text(l.ppDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.ppCancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l.ppDelete)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ProgressPhotoStore.delete(photo.id);
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.ppDeleted)));
    } catch (e) {
      debugPrint('Xóa ảnh thất bại: $e');
      messenger.showSnackBar(SnackBar(content: Text(l.ppDeleteFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String v(double? x, String unit) => x == null ? l.ppNoData : '${x.toStringAsFixed(1)} $unit';
    Widget row(String k, String val) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(k, style: TextStyle(color: TColor.gray, fontSize: 14)),
            Text(val, style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
        );
    return Scaffold(
      backgroundColor: TColor.white,
      appBar: AppBar(
        backgroundColor: TColor.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: TColor.black),
        title: Text(l.ppPhotoDetail, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
        actions: [IconButton(tooltip: l.ppDelete, onPressed: () => _delete(context), icon: Icon(LucideIcons.trash2, color: TColor.black))],
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        AspectRatio(aspectRatio: 3 / 4, child: PhotoTile(photo: photo)),
        const SizedBox(height: 16),
        row(l.ppAngle, photoAngleLabel(context, photo.angle)),
        row(l.ppDate, fmtPhotoDate(photo.takenAt)),
        Text(l.ppMetrics, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
        row(l.ppWeight, v(photo.weightKg, 'kg')),
        row(l.ppHeight, v(photo.heightCm, 'cm')),
        row(l.ppBmi, v(photo.bmi, '')),
        row(l.ppBodyFat.split(' - ').first, v(photo.bodyFatPct, '%')),
      ]),
    );
  }
}
