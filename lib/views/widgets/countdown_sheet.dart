import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../features/notifications/reminders.dart';
import '../../features/timer/countdown.dart';
import '../common/colo_extension.dart';
import 'round_button.dart';

/// Hẹn giờ đếm ngược (nghỉ giữa hiệp / thời gian tập) dạng bottom sheet.
Future<void> showCountdownSheet(BuildContext context, {int seconds = 60}) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: TColor.white,
      isScrollControlled: true,
      builder: (_) => _CountdownSheet(seconds: seconds),
    );

class _CountdownSheet extends StatefulWidget {
  final int seconds;
  const _CountdownSheet({required this.seconds});

  @override
  State<_CountdownSheet> createState() => _CountdownSheetState();
}

class _CountdownSheetState extends State<_CountdownSheet> {
  static const _presets = [30, 60, 90, 120, 300];
  static final _notifId = Reminders.idFor('rest_timer', 3);
  late final _c = Countdown(widget.seconds)..addListener(_onTick);

  void _onTick() {
    if (_c.finished) {
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
    }
    setState(() {});
  }

  void _toggle() {
    final l = context.l10n;
    if (_c.running) {
      _c.pause();
      Reminders.cancel([_notifId]);
    } else {
      _c.start();
      // Báo cả khi app đang ở nền.
      Reminders.once(_notifId, l.kitActTimerTitle, l.kitActTimerDone,
          DateTime.now().add(Duration(seconds: _c.remaining)));
    }
  }

  void _reset([int? s]) {
    _c.reset(s);
    Reminders.cancel([_notifId]);
  }

  @override
  void dispose() {
    if (_c.running) Reminders.cancel([_notifId]);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(25, 20, 25, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.kitActTimerTitle, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          SizedBox(
            width: 180,
            height: 180,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: _c.progress,
                  strokeWidth: 10,
                  backgroundColor: TColor.lightGray,
                  valueColor: AlwaysStoppedAnimation(TColor.primaryColor1),
                ),
              ),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text(mmss(_c.remaining),
                    style: TextStyle(color: TColor.black, fontSize: 36, fontWeight: FontWeight.w700)),
                if (_c.finished) Text(l.kitActTimerDone, style: TextStyle(color: TColor.secondaryColor1, fontSize: 12)),
              ]),
            ]),
          ),
          const SizedBox(height: 20),
          Wrap(spacing: 8, children: [
            for (final s in _presets)
              ChoiceChip(
                label: Text(mmss(s)),
                selected: _c.total == s,
                onSelected: (_) => _reset(s),
              ),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: RoundButton(
                title: l.kitActTimerReset,
                type: RoundButtonType.bgSGradient,
                elevation: 0,
                onPressed: () => _reset(),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: RoundButton(
                title: _c.running ? l.kitActTimerPause : l.kitActTimerStart,
                elevation: 0,
                onPressed: _toggle,
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
