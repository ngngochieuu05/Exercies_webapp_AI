import '../common/app_popup.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/controllers/progress_photo_controller.dart';
import 'package:exercies_app_vlm/models/progress_photo_store.dart' show ProgressPhoto;
import 'package:exercies_app_vlm/views/widgets/round_button.dart';
import 'package:exercies_app_vlm/views/photo_progress/result_view.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../common/colo_extension.dart';
import 'photo_progress_view.dart';

class ComparisonView extends StatefulWidget {
  const ComparisonView({super.key});

  @override
  State<ComparisonView> createState() => _ComparisonViewState();
}

class _ComparisonViewState extends State<ComparisonView> {
  final _c = ProgressPhotoController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<ProgressPhoto?> _pick(ProgressPhoto? exclude) {
    final l = context.l10n;
    final all = _c.selectable(exclude);
    return showModalBottomSheet<ProgressPhoto>(
      context: context,
      isScrollControlled: true,
      backgroundColor: TColor.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, scroll) => Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l.ppSelectPhoto, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          Expanded(
            child: GridView.builder(
              controller: scroll,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.78),
              itemCount: all.length,
              itemBuilder: (_, i) {
                final p = all[i];
                return Column(children: [
                  Expanded(child: SizedBox.expand(child: PhotoTile(photo: p, onTap: () => Navigator.pop(ctx, p)))),
                  const SizedBox(height: 4),
                  Text('${fmtPhotoDate(p.takenAt)}\n${photoAngleLabel(context, p.angle)}',
                      textAlign: TextAlign.center, style: TextStyle(color: TColor.gray, fontSize: 12)),
                ]);
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _slot(String title, ProgressPhoto? p, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(15)),
          child: Row(children: [
            SizedBox(width: 64, height: 64, child: p == null ? Icon(LucideIcons.image, color: TColor.gray) : PhotoTile(photo: p)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(color: TColor.gray, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  p == null ? context.l10n.ppSelectPhoto : '${fmtPhotoDate(p.takenAt)} - ${photoAngleLabel(context, p.angle)}',
                  style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ]),
            ),
            Icon(LucideIcons.chevronRight, color: TColor.gray),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _c, builder: (context, _) => _body(context));

  Widget _body(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: TColor.black),
        title: Text(l.kitPhotoComparison, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      backgroundColor: TColor.white,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          _slot(l.ppPickFirst, _c.first, () async {
            final p = await _pick(_c.second);
            if (p != null) _c.selectFirst(p);
          }),
          const SizedBox(height: 15),
          _slot(l.ppPickSecond, _c.second, () async {
            final p = await _pick(_c.first);
            if (p != null) _c.selectSecond(p);
          }),
          const Spacer(),
          RoundButton(
            title: l.kitPhotoCompare,
            onPressed: () {
              final pair = _c.orderedPair;
              if (pair == null) {
                AppPopup.show(context, l.ppPickBoth);
                return;
              }
              Navigator.push(context, MaterialPageRoute(builder: (_) => ResultView(before: pair.$1, after: pair.$2)));
            },
          ),
          const SizedBox(height: 15),
        ]),
      ),
    );
  }
}
