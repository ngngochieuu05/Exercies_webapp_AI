import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/locale_mode.dart';
import '../../../core/theme_mode.dart';
import '../../../data/api_service.dart';
import '../../../data/profile_extras.dart';
import '../../../data/session.dart';
import '../../../data/user_profile.dart';
import '../../../data/workout_log.dart';
import '../../common/colo_extension.dart';
import '../../common_widget/profile_avatar.dart';
import '../../common_widget/round_button.dart';
import '../../common_widget/round_textfield.dart';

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
  late String? _gender = ProfileStore.profile.value.gender.isEmpty ? null : ProfileStore.profile.value.gender;
  late String _goal = ProfileStore.profile.value.goal;
  late String? _avatar = ProfileStore.profile.value.avatarPath;
  final _picked = <String>[]; // ảnh đã chép trong lần sửa này; ảnh không được lưu sẽ bị xóa khi đóng

  static String _fmt(double? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : '$v');

  @override
  void dispose() {
    for (final c in [_name, _height, _weight, _year]) {
      c.dispose();
    }
    for (final f in _picked) {
      if (f != ProfileStore.profile.value.avatarPath) File(f).delete().ignore();
    }
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final y = int.tryParse(_year.text);
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(y ?? now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (d == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    setState(() => _year.text = '${two(d.day)}/${two(d.month)}/${d.year}');
  }

  Future<void> _changeAvatar() async {
    final l = context.l10n;
    Widget item(IconData icon, String text, Object value) => ListTile(
          leading: Icon(icon, color: TColor.gray),
          title: Text(text, style: TextStyle(color: TColor.black, fontSize: 14)),
          onTap: () => Navigator.pop(context, value),
        );
    final choice = await showModalBottomSheet<Object>(
      context: context,
      backgroundColor: TColor.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          item(Icons.photo_library_outlined, l.profAvatarGallery, ImageSource.gallery),
          item(Icons.photo_camera_outlined, l.profAvatarCamera, ImageSource.camera),
          if (_avatar != null) item(Icons.delete_outline, l.profAvatarRemove, false),
        ]),
      ),
    );
    if (choice == false) return setState(() => _avatar = null);
    if (choice is! ImageSource) return;
    try {
      final x = await ImagePicker().pickImage(source: choice, maxWidth: 512, maxHeight: 512, imageQuality: 85);
      if (x == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final ext = x.path.contains('.') ? x.path.substring(x.path.lastIndexOf('.')) : '.jpg';
      // Tên theo user id + thời điểm: tên mới mỗi lần để Image.file không dùng ảnh cũ trong cache.
      final dest = '${dir.path}/avatar_${Session.userId ?? 'local'}_${DateTime.now().millisecondsSinceEpoch}$ext';
      await File(x.path).copy(dest);
      _picked.add(dest);
      if (mounted) setState(() => _avatar = dest);
    } catch (e) {
      debugPrint('Chọn ảnh đại diện thất bại: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.profAvatarFailed)));
    }
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    final l = context.l10n;
    final h = double.tryParse(_height.text.trim().replaceAll(',', '.'));
    final w = double.tryParse(_weight.text.trim().replaceAll(',', '.'));
    final y = int.tryParse(_year.text.split('/').last); // "dd/mm/yyyy" hoặc chỉ năm
    if (_height.text.isNotEmpty && (h == null || h < 50 || h > 250)) return _snack(l.profErrHeight);
    if (_weight.text.isNotEmpty && (w == null || w < 20 || w > 400)) return _snack(l.profErrWeight);
    if (_year.text.isNotEmpty && (y == null || y < 1900 || y > DateTime.now().year)) return _snack(l.profErrYear);
    final old = ProfileStore.profile.value.avatarPath;
    final oldW = ProfileStore.profile.value.weightKg;
    await ProfileStore.save(UserProfile(
      name: _name.text.trim(),
      gender: _gender ?? '',
      goal: _goal,
      birthYear: y,
      heightCm: h,
      weightKg: w,
      notifications: ProfileStore.profile.value.notifications,
      avatarPath: _avatar,
    ));
    if (w != null && w != oldW) await ProfileExtras.logWeight(w, heightCm: h);
    if (old != _avatar) {
      ProfileExtras.syncAvatar(_avatar);
      if (old != null) File(old).delete().ignore();
    }
    if (!mounted) return;
    _snack(l.profSaved);
    Navigator.pop(context);
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8, top: 15),
        child: Text(text, style: TextStyle(color: TColor.black, fontSize: 12, fontWeight: FontWeight.w600)),
      );

  /// Ô nhập số kèm ô đơn vị gradient, giống màn hoàn thiện hồ sơ.
  Widget _numField(TextEditingController c, String hint, String icon, String unit) => Row(children: [
        Expanded(
          child: RoundTextField(
            controller: c,
            hitText: hint,
            icon: icon,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(gradient: LinearGradient(colors: TColor.secondaryG), borderRadius: BorderRadius.circular(15)),
          child: Text(unit, style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final goals = {'build_muscle': l.profGoalMuscle, 'stay_fit': l.profGoalFit, 'lose_fat': l.profGoalLose};
    return ProfileSubPage(
      title: l.kitProfilePersonal,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: Semantics(
                button: true,
                label: l.profAvatarChange,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _changeAvatar,
                  child: Stack(children: [
                    ProfileAvatar(path: _avatar, size: 90),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: TColor.primaryG),
                          shape: BoxShape.circle,
                          border: Border.all(color: TColor.white, width: 2),
                        ),
                        child: Icon(Icons.photo_camera, size: 14, color: Colors.white),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            _label(l.profName),
            RoundTextField(controller: _name, hitText: l.profNoName, icon: "assets/kit/img/user_text.png"),
            _label(l.profGender),
            Container(
              decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(15)),
              child: Row(children: [
                Container(
                  alignment: Alignment.center,
                  width: 50,
                  height: 50,
                  child: Image.asset("assets/kit/img/gender.png", width: 20, height: 20, fit: BoxFit.contain, color: TColor.gray),
                ),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _gender,
                      isExpanded: true,
                      hint: Text(l.kitAuthChooseGender, style: TextStyle(color: TColor.gray, fontSize: 12)),
                      items: {'male': l.profMale, 'female': l.profFemale, 'other': l.profOther}
                          .entries
                          .map((e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(e.value, style: TextStyle(color: TColor.black, fontSize: 14)),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _gender = v),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ]),
            ),
            _label(l.kitAuthDob),
            RoundTextField(
              controller: _year,
              hitText: l.kitAuthDob,
              icon: "assets/kit/img/date.png",
              readOnly: true,
              onTap: _pickDob,
            ),
            _label(l.kitProfileHeight),
            _numField(_height, l.kitAuthHeight, "assets/kit/img/hight.png", l.kitAuthCm),
            _label(l.kitProfileWeight),
            _numField(_weight, l.kitAuthWeight, "assets/kit/img/weight.png", l.kitAuthKg),
            _label(l.profGoal),
            Row(children: [
              for (final e in goals.entries) ...[
                if (e.key != goals.keys.first) const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => setState(() => _goal = e.key),
                    child: Container(
                      height: 50,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: _goal == e.key ? null : TColor.lightGray,
                        gradient: _goal == e.key ? LinearGradient(colors: TColor.primaryG) : null,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        e.value,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _goal == e.key ? Colors.white : TColor.gray,
                          fontSize: 12,
                          fontWeight: _goal == e.key ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 30),
            RoundButton(title: l.kitWorkSave, onPressed: _save),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Tiến trình cân nặng
class WeightProgressView extends StatelessWidget {
  const WeightProgressView({super.key});

  Future<void> _add(BuildContext context) async {
    final l = context.l10n;
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.profWeightLog),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(hintText: l.profWeightPrompt),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.profCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.profConfirm)),
        ],
      ),
    );
    final kg = double.tryParse(c.text.trim().replaceAll(',', '.'));
    c.dispose();
    if (ok != true) return;
    if (kg == null || kg < 20 || kg > 400) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.profErrWeight)));
      return;
    }
    await ProfileExtras.logWeight(kg);
    await ProfileStore.save(ProfileStore.profile.value.copyWith(weightKg: kg)); // cân nặng hiện tại = bản ghi mới nhất
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ProfileSubPage(
      title: l.profWeightProgress,
      body: ValueListenableBuilder<List<WeightEntry>>(
        valueListenable: ProfileExtras.weights,
        builder: (context, list, _) {
          final rev = list.reversed.toList();
          String two(int n) => n.toString().padLeft(2, '0');
          return Column(children: [
            Expanded(
              child: rev.isEmpty
                  ? Center(child: Text(l.profWeightEmpty, style: TextStyle(color: TColor.gray)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                      itemCount: rev.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final e = rev[i];
                        final d = i + 1 < rev.length ? e.kg - rev[i + 1].kg : null;
                        final delta = d == null || d == 0 ? '' : '  -  ${d > 0 ? '+' : ''}${d.toStringAsFixed(1)} kg';
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${e.kg == e.kg.roundToDouble() ? e.kg.round() : e.kg.toStringAsFixed(1)} kg',
                              style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w500)),
                          subtitle: Text('${two(e.day.day)}/${two(e.day.month)}/${e.day.year}$delta',
                              style: TextStyle(color: TColor.gray, fontSize: 12)),
                          trailing: IconButton(
                            icon: Icon(LucideIcons.trash2, size: 18, color: TColor.gray),
                            onPressed: () => ProfileExtras.deleteWeight(e),
                          ),
                        );
                      },
                    ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(25, 8, 25, 15),
                child: RoundButton(title: l.profWeightLog, onPressed: () => _add(context)),
              ),
            ),
          ]);
        },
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
                  color: TColor.card,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                ),
                child: Row(children: [
                  Icon(cur >= goal ? Icons.emoji_events : Icons.lock_outline,
                      color: cur >= goal ? TColor.primaryColor1 : TColor.gray),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w600)),
                      Text(desc, style: TextStyle(color: TColor.gray, fontSize: 12)),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: (cur / goal).clamp(0, 1).toDouble(),
                        minHeight: 4,
                        color: TColor.primaryColor1,
                        backgroundColor: TColor.lightGray,
                        borderRadius: BorderRadius.circular(2),
                      ),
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

  static TextStyle get _title => TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w500);
  static TextStyle get _sub => TextStyle(color: TColor.gray, fontSize: 12);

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
          title: Text(l.setAccount, style: _title),
          subtitle: Text(Session.isGuest ? l.setGuestAccount : (Session.email ?? '-'), style: _sub),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(Session.isGuest ? l.setLeaveGuest : l.setSignOut, style: const TextStyle(color: Colors.red, fontSize: 14)),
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
            title: Text(l.kitProfileLanguage, style: _title),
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
        ValueListenableBuilder<ThemeMode>(
          valueListenable: themeMode,
          builder: (context, mode, _) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.themeTooltip, style: _title),
            trailing: DropdownButton<ThemeMode>(
              value: mode,
              onChanged: (v) => setThemeMode(v ?? ThemeMode.system),
              items: [
                DropdownMenuItem(value: ThemeMode.system, child: Text(l.themeSystem)),
                DropdownMenuItem(value: ThemeMode.light, child: Text(l.themeLight)),
                DropdownMenuItem(value: ThemeMode.dark, child: Text(l.themeDark)),
              ],
            ),
          ),
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.setClearSchedule, style: _title),
          subtitle: Text(l.setClearScheduleDesc, style: _sub),
          onTap: () => _confirm(context, l.setClearSchedule, l.setClearScheduleDesc,
              () => clearKeys(['schedule_items']), l.setDone),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.setClearProfile, style: _title),
          subtitle: Text(l.setClearProfileDesc, style: _sub),
          onTap: () => _confirm(context, l.setClearProfile, l.setClearProfileDesc, ProfileStore.clear, l.setDone),
        ),
        const Divider(),
        ListTile(contentPadding: EdgeInsets.zero, title: Text(l.setAbout, style: _title), subtitle: Text(l.appTitle, style: _sub)),
      ]),
    );
  }
}
