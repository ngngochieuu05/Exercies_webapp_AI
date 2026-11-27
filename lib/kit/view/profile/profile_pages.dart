import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/locale_mode.dart';
import '../../../data/api_service.dart';
import '../../../data/session.dart';
import '../../../data/user_profile.dart';
import '../../../data/workout_log.dart';
import '../../common/colo_extension.dart';
import '../../common_widget/round_button.dart';

/// Khung trang con của Profile: nút quay lại kiểu kit + tiêu đề.
class ProfileSubPage extends StatelessWidget {
  final String title;
  final Widget body;
  const ProfileSubPage({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: TColor.white,
        appBar: AppBar(
          backgroundColor: TColor.white,
          centerTitle: true,
          elevation: 0,
          leading: InkWell(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.all(8),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(10)),
              child: Image.asset("assets/kit/img/black_btn.png", width: 15, height: 15, fit: BoxFit.contain),
            ),
          ),
          title: Text(title, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        body: body,
      );
}

// ---------------------------------------------------------------- Dữ liệu cá nhân
class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});
  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  late final _name = TextEditingController(text: ProfileStore.profile.value.name);
  late final _height = TextEditingController(text: _fmt(ProfileStore.profile.value.heightCm));
  late final _weight = TextEditingController(text: _fmt(ProfileStore.profile.value.weightKg));
  late final _year = TextEditingController(text: '${ProfileStore.profile.value.birthYear ?? ''}');
  late String _gender = ProfileStore.profile.value.gender;
  late String _goal = ProfileStore.profile.value.goal;
  String? _error;

  static String _fmt(double? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : '$v');

  @override
  void dispose() {
    for (final c in [_name, _height, _weight, _year]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final h = double.tryParse(_height.text.replaceAll(',', '.'));
    final w = double.tryParse(_weight.text.replaceAll(',', '.'));
    final y = int.tryParse(_year.text);
    if (_height.text.isNotEmpty && (h == null || h < 50 || h > 250)) return setState(() => _error = l.profErrHeight);
    if (_weight.text.isNotEmpty && (w == null || w < 20 || w > 400)) return setState(() => _error = l.profErrWeight);
    if (_year.text.isNotEmpty && (y == null || y < 1900 || y > DateTime.now().year)) {
      return setState(() => _error = l.profErrYear);
    }
    await ProfileStore.save(UserProfile(
      name: _name.text.trim(),
      gender: _gender,
      goal: _goal,
      birthYear: y,
      heightCm: h,
      weightKg: w,
      notifications: ProfileStore.profile.value.notifications,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.profSaved)));
    Navigator.pop(context);
  }

  Widget _field(String label, TextEditingController c, {TextInputType? type, List<TextInputFormatter>? fmt}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          keyboardType: type,
          inputFormatters: fmt,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        ),
      );

  Widget _choice(String label, String value, Map<String, String> opts, ValueChanged<String> on) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InputDecorator(
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          child: Wrap(spacing: 8, children: [
            for (final e in opts.entries)
              ChoiceChip(label: Text(e.value), selected: value == e.key, onSelected: (_) => setState(() => on(e.key))),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final num = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    return ProfileSubPage(
      title: l.kitProfilePersonal,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _field(l.profName, _name),
          _choice(l.profGender, _gender, {'male': l.profMale, 'female': l.profFemale, 'other': l.profOther},
              (v) => _gender = v),
          _field(l.profBirthYear, _year, type: TextInputType.number, fmt: [FilteringTextInputFormatter.digitsOnly]),
          _field('${l.kitProfileHeight} (cm)', _height, type: TextInputType.number, fmt: num),
          _field('${l.kitProfileWeight} (kg)', _weight, type: TextInputType.number, fmt: num),
          _choice(l.profGoal, _goal, {'lose_fat': l.profGoalLose, 'build_muscle': l.profGoalMuscle, 'stay_fit': l.profGoalFit},
              (v) => _goal = v),
          if (_error != null)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: const TextStyle(color: Colors.red))),
          RoundButton(title: l.kitWorkSave, onPressed: _save),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Dữ liệu tập (dùng chung)
class _LogsLoader extends StatefulWidget {
  final Widget Function(BuildContext, List<WorkoutLog>, Map<String, String>) builder;
  const _LogsLoader(this.builder);
  @override
  State<_LogsLoader> createState() => _LogsLoaderState();
}

class _LogsLoaderState extends State<_LogsLoader> {
  List<WorkoutLog>? _logs;
  Map<String, String> _names = {};
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      _names = await loadExerciseNames();
    } catch (_) {}
    try {
      final l = newestFirst(await ApiService.getWorkouts());
      if (mounted) setState(() => _logs = l);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_failed) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.profLoadFailed),
          TextButton(onPressed: _load, child: Text(l.profRetry)),
        ]),
      );
    }
    if (_logs == null) return const Center(child: CircularProgressIndicator());
    return widget.builder(context, _logs!, _names);
  }
}

// ---------------------------------------------------------------- Lịch sử hoạt động
class ActivityHistoryView extends StatelessWidget {
  const ActivityHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ProfileSubPage(
      title: l.kitProfileActivityHistory,
      body: _LogsLoader((context, logs, names) {
        if (logs.isEmpty) return Center(child: Text(l.profNoHistory, style: TextStyle(color: TColor.gray)));
        final now = DateTime.now();
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          itemCount: logs.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final g = logs[i];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(names[g.exerciseId] ?? g.exerciseId,
                  style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text('${l.actSetsReps(g.sets, g.reps)}  -  ${agoText(l, g.completedAt!, now)}',
                  style: TextStyle(color: TColor.gray, fontSize: 12)),
            );
          },
        );
      }),
    );
  }
}

// ---------------------------------------------------------------- Thành tích
/// Số ngày liên tiếp có tập, tính lùi từ hôm nay (hôm nay chưa tập thì tính từ hôm qua).
int currentStreak(List<WorkoutLog> logs, DateTime now) {
  int dayNo(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;
  final days = {for (final g in logs) if (g.completedAt != null) dayNo(g.completedAt!)};
  var d = dayNo(now);
  if (!days.contains(d)) d--;
  var n = 0;
  while (days.contains(d)) {
    n++;
    d--;
  }
  return n;
}

class AchievementsView extends StatelessWidget {
  const AchievementsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ProfileSubPage(
      title: l.kitProfileAchievement,
      body: _LogsLoader((context, logs, names) {
        final reps = logs.fold<int>(0, (a, g) => a + g.totalReps);
        final streak = currentStreak(logs, DateTime.now());
        // (tên, mô tả, hiện có, mục tiêu)
        final items = [
          (l.achFirst, l.achFirstDesc, logs.length, 1),
          (l.achTen, l.achTenDesc, logs.length, 10),
          (l.achReps100, l.achReps100Desc, reps, 100),
          (l.achReps1000, l.achReps1000Desc, reps, 1000),
          (l.achStreak3, l.achStreak3Desc, streak, 3),
          (l.achStreak7, l.achStreak7Desc, streak, 7),
        ];
        return ListView(
          padding: const EdgeInsets.all(25),
          children: [
            for (final (title, desc, cur, goal) in items)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TColor.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                ),
                child: Row(children: [
                  Icon(cur >= goal ? Icons.emoji_events : Icons.lock_outline,
                      color: cur >= goal ? TColor.primaryColor1 : TColor.gray),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: TextStyle(color: TColor.black, fontWeight: FontWeight.w600)),
                      Text(desc, style: TextStyle(color: TColor.gray, fontSize: 12)),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(value: (cur / goal).clamp(0, 1).toDouble(), minHeight: 4),
                    ]),
                  ),
                  const SizedBox(width: 10),
                  Text('${cur > goal ? goal : cur}/$goal', style: TextStyle(color: TColor.gray, fontSize: 12)),
                ]),
              ),
          ],
        );
      }),
    );
  }
}

// ---------------------------------------------------------------- Liên hệ
class ContactView extends StatelessWidget {
  const ContactView({super.key});

  static const email = 'ngngochieuu05@gmail.com'; // chỗ để user sửa thành địa chỉ hỗ trợ thật
  static const repo = 'https://github.com/ngngochieuu05/Exercies_webapp_AI';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget row(String label, String value) => ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: TextStyle(color: TColor.gray, fontSize: 12)),
          subtitle: Text(value, style: TextStyle(color: TColor.black, fontSize: 14)),
          trailing: IconButton(
            icon: const Icon(Icons.copy, size: 18),
            tooltip: l.profCopy,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: value));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.profCopied)));
              }
            },
          ),
        );
    return ProfileSubPage(
      title: l.kitProfileContact,
      body: ListView(padding: const EdgeInsets.all(25), children: [
        Text(l.profContactIntro, style: TextStyle(color: TColor.gray, fontSize: 13)),
        const SizedBox(height: 10),
        row('Email', email),
        row('GitHub', repo),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Chính sách
class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final parts = [
      (l.privDataTitle, l.privDataBody),
      (l.privCameraTitle, l.privCameraBody),
      (l.privNotifTitle, l.privNotifBody),
      (l.privDeleteTitle, l.privDeleteBody),
    ];
    return ProfileSubPage(
      title: l.kitProfilePrivacy,
      body: ListView(padding: const EdgeInsets.all(25), children: [
        for (final (t, b) in parts) ...[
          Text(t, style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(b, style: TextStyle(color: TColor.gray, fontSize: 13, height: 1.4)),
          const SizedBox(height: 18),
        ],
      ]),
    );
  }
}

// ---------------------------------------------------------------- Cài đặt
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  Future<void> _confirm(BuildContext context, String title, String body, Future<void> Function() action, String done) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.profCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.profConfirm)),
        ],
      ),
    );
    if (ok != true) return;
    await action();
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Future<void> clearKeys(List<String> keys) async {
      final p = await SharedPreferences.getInstance();
      for (final k in keys) {
        await p.remove(k);
      }
    }

    return ProfileSubPage(
      title: l.kitProfileSetting,
      body: ListView(padding: const EdgeInsets.all(25), children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.setAccount),
          subtitle: Text(Session.isGuest ? l.setGuestAccount : (Session.email ?? '-')),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(Session.isGuest ? l.setLeaveGuest : l.setSignOut, style: const TextStyle(color: Colors.red)),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(Session.isGuest ? l.setLeaveGuest : l.setSignOut),
                content: Text(Session.isGuest ? l.setLeaveGuestDesc : l.setSignOutDesc),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.profCancel)),
                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.profConfirm)),
                ],
              ),
            );
            if (ok != true) return;
            await Session.signOut();
            if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
          },
        ),
        const Divider(),
        ValueListenableBuilder<Locale?>(
          valueListenable: localeMode,
          builder: (context, loc, _) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.kitProfileLanguage),
            trailing: DropdownButton<String>(
              value: loc?.languageCode ?? 'system',
              onChanged: (v) => setLocaleMode(v == null || v == 'system' ? null : Locale(v)),
              items: [
                DropdownMenuItem(value: 'system', child: Text(l.kitProfileLangSystem)),
                DropdownMenuItem(value: 'vi', child: Text(l.kitProfileLangVi)),
                DropdownMenuItem(value: 'en', child: Text(l.kitProfileLangEn)),
              ],
            ),
          ),
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.setClearSchedule),
          subtitle: Text(l.setClearScheduleDesc, style: const TextStyle(fontSize: 12)),
          onTap: () => _confirm(context, l.setClearSchedule, l.setClearScheduleDesc,
              () => clearKeys(['schedule_items']), l.setDone),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.setClearProfile),
          subtitle: Text(l.setClearProfileDesc, style: const TextStyle(fontSize: 12)),
          onTap: () => _confirm(context, l.setClearProfile, l.setClearProfileDesc, ProfileStore.clear, l.setDone),
        ),
        const Divider(),
        ListTile(contentPadding: EdgeInsets.zero, title: Text(l.setAbout), subtitle: Text(l.appTitle)),
      ]),
    );
  }
}
