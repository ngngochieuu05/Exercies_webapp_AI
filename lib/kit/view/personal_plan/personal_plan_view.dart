import 'package:material_ui/material_ui.dart';

import '../../../data/exercise.dart';
import '../../../data/exercise_repository.dart';
import '../../../data/personal_plan.dart';
import '../../../data/session.dart';
import '../../../data/user_profile.dart';
import '../../common/colo_extension.dart';
import '../workout_tracker/exercises_stpe_details.dart';

class PersonalPlanView extends StatefulWidget {
  const PersonalPlanView({super.key, this.onboarding = false});
  final bool onboarding;

  @override
  State<PersonalPlanView> createState() => _PersonalPlanViewState();
}

class _PersonalPlanViewState extends State<PersonalPlanView> {
  late PlanPreferences _preferences;
  late Future<List<Exercise>> _catalog;
  bool _preview = false;
  bool _saving = false;
  String? _error;

  bool get _vi => Localizations.localeOf(context).languageCode == 'vi';
  String tr(String vi, String en) => _vi ? vi : en;
  static const _daysVi = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  static const _daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _preferences = PersonalPlanStore.current ?? const PlanPreferences();
    _preview = PersonalPlanStore.current != null;
    _catalog = ExerciseRepository.instance.all();
  }

  String _time(int minutes) => '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

  void _toggleDay(int day) {
    final days = {..._preferences.weekdays};
    if (days.contains(day)) {
      if (days.length <= 2) return;
      days.remove(day);
    } else {
      if (days.length >= 5) return;
      days.add(day);
    }
    setState(() => _preferences = _preferences.copyWith(weekdays: days.toList()..sort()));
  }

  Future<void> _chooseWakeTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _preferences.wakeMinutes ~/ 60, minute: _preferences.wakeMinutes % 60),
    );
    if (t != null) setState(() => _preferences = _preferences.copyWith(wakeMinutes: t.hour * 60 + t.minute));
  }

  Future<void> _save() async {
    final uid = Session.userId;
    if (uid == null || _saving) return;
    setState(() { _saving = true; _error = null; });
    try {
      await PersonalPlanStore.save(uid, _preferences);
      Session.refreshPlanStage();
      if (!mounted) return;
      if (!widget.onboarding) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _error = tr('Không lưu được kế hoạch. Hãy thử lại.', 'Could not save the plan. Please retry.'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _skip() async {
    final uid = Session.userId;
    if (uid == null || _saving) return;
    setState(() { _saving = true; _error = null; });
    try {
      await PersonalPlanStore.skip(uid);
      Session.refreshPlanStage();
    } catch (_) {
      if (mounted) setState(() => _error = tr('Không thể bỏ qua lúc này. Hãy thử lại.', 'Could not skip right now. Please retry.'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _section(String title, Widget child) => Card(
    color: TColor.card,
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        child,
      ]),
    ),
  );

  Widget _choice<T>(T value, T selected, String label, ValueChanged<T> onSelected) =>
      ChoiceChip(label: Text(label), selected: value == selected, onSelected: (_) => onSelected(value));

  Widget _form() {
    final p = ProfileStore.profile.value;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        tr('Từ thông tin hồ sơ và thói quen của bạn, app sẽ đề xuất một kế hoạch có thể chỉnh sửa.',
            'Your profile and preferences will shape an editable weekly plan.'),
        style: TextStyle(color: TColor.gray),
      ),
      const SizedBox(height: 14),
      _section(tr('Thông tin đã có', 'Your profile'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${tr('Mục tiêu', 'Goal')}: ${switch (p.goal) { 'lose_fat' => tr('Giảm mỡ', 'Lose fat'), 'build_muscle' => tr('Tăng cơ', 'Build muscle'), _ => tr('Duy trì sức khỏe', 'Stay fit') }}'),
        Text('BMI: ${p.bmi?.toStringAsFixed(1) ?? '—'}'),
        Text(tr('BMI chỉ là một chỉ số tham khảo; kế hoạch còn dựa vào lịch và khả năng tập của bạn.',
                'BMI is one reference point; your schedule and training experience also matter.'),
            style: TextStyle(color: TColor.gray, fontSize: 12)),
      ])),
      _section(tr('Ngày tập mỗi tuần', 'Training days each week'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('Chọn 2–5 ngày. Ngày còn lại là ngày nghỉ hoặc vận động nhẹ.',
            'Choose 2–5 days. The other days are for rest or light activity.')),
        const SizedBox(height: 8),
        Wrap(spacing: 6, children: [
          for (var day = 1; day <= 7; day++)
            FilterChip(
              label: Text((_vi ? _daysVi : _daysEn)[day - 1]),
              selected: _preferences.weekdays.contains(day),
              onSelected: (_) => _toggleDay(day),
            ),
        ]),
      ])),
      _section(tr('Cách tập', 'Training preferences'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('Kinh nghiệm', 'Experience')),
        Wrap(spacing: 8, children: [
          _choice('beginner', _preferences.experience, tr('Mới bắt đầu', 'Beginner'),
              (v) => setState(() => _preferences = _preferences.copyWith(experience: v))),
          _choice('regular', _preferences.experience, tr('Đã tập thường xuyên', 'Regular'),
              (v) => setState(() => _preferences = _preferences.copyWith(experience: v))),
        ]),
        const SizedBox(height: 8),
        Text(tr('Thời lượng mỗi buổi', 'Minutes per session')),
        Wrap(spacing: 8, children: [
          for (final n in [20, 30, 45])
            _choice(n, _preferences.minutesPerSession, '$n ${tr('phút', 'min')}',
                (v) => setState(() => _preferences = _preferences.copyWith(minutesPerSession: v))),
        ]),
        const SizedBox(height: 8),
        Text(tr('Dụng cụ có sẵn', 'Available equipment')),
        Wrap(spacing: 8, children: [
          _choice('body_weight', _preferences.equipment, tr('Không có', 'None'),
              (v) => setState(() => _preferences = _preferences.copyWith(equipment: v))),
          _choice('dumbbell', _preferences.equipment, tr('Tạ tay', 'Dumbbells'),
              (v) => setState(() => _preferences = _preferences.copyWith(equipment: v))),
          _choice('gym', _preferences.equipment, 'Gym',
              (v) => setState(() => _preferences = _preferences.copyWith(equipment: v))),
        ]),
      ])),
      _section(tr('Ăn uống', 'Food preferences'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, children: [
          _choice('balanced', _preferences.diet, tr('Ăn đa dạng', 'Mixed diet'),
              (v) => setState(() => _preferences = _preferences.copyWith(diet: v))),
          _choice('vegetarian', _preferences.diet, tr('Ăn chay', 'Vegetarian'),
              (v) => setState(() => _preferences = _preferences.copyWith(diet: v))),
        ]),
        Text(tr('Loại thực phẩm cần tránh', 'Foods to avoid')),
        Wrap(spacing: 8, children: [
          for (final (key, vi, en) in [
            ('egg', 'Trứng', 'Egg'),
            ('milk', 'Sữa', 'Milk'),
            ('fish', 'Cá', 'Fish'),
          ])
            FilterChip(
              label: Text(tr(vi, en)),
              selected: _preferences.allergies.contains(key),
              onSelected: (selected) {
                final updated = {..._preferences.allergies};
                selected ? updated.add(key) : updated.remove(key);
                setState(() => _preferences = _preferences.copyWith(allergies: updated));
              },
            ),
        ]),
        Text(tr('Hãy tự kiểm tra thành phần món ăn trước khi dùng.', 'Always check ingredients before eating.'),
            style: TextStyle(color: TColor.gray, fontSize: 12)),
      ])),
      _section(tr('Giấc ngủ và sức khỏe', 'Sleep and health'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tr('Giờ cần thức dậy', 'Wake-up time')),
          trailing: Text(_time(_preferences.wakeMinutes)),
          onTap: _chooseWakeTime,
        ),
        Text(tr('Thời gian ngủ mong muốn', 'Desired sleep duration')),
        Wrap(spacing: 8, children: [
          for (final n in [7, 8, 9, 10])
            _choice(n, _preferences.sleepHours, '$n ${tr('giờ', 'hours')}',
                (v) => setState(() => _preferences = _preferences.copyWith(sleepHours: v))),
        ]),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tr('Tôi có chấn thương hoặc vấn đề sức khỏe cần lưu ý',
              'I have an injury or health concern')),
          value: _preferences.needsProfessionalAdvice,
          onChanged: (v) => setState(() => _preferences = _preferences.copyWith(needsProfessionalAdvice: v ?? false)),
        ),
      ])),
      FilledButton(
        onPressed: () => setState(() => _preview = true),
        child: Text(tr('Xem kế hoạch gợi ý', 'Preview suggestions')),
      ),
    ]);
  }

  Widget _plan(List<Exercise> catalog) {
    final plan = PersonalPlanGenerator.generate(ProfileStore.profile.value, _preferences, catalog);
    final labels = _vi ? _daysVi : _daysEn;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr('Bạn có thể quay lại để đổi ngày tập, thức ăn cần tránh hoặc giờ ngủ trước khi lưu.',
              'Change your days, food restrictions or sleep time before saving.'),
          style: TextStyle(color: TColor.gray)),
      const SizedBox(height: 12),
      _section(tr('Lịch tập tuần', 'Weekly training'), Column(children: [
        for (var day = 1; day <= 7; day++)
          Builder(builder: (_) {
            final workout = plan.workouts.where((w) => w.weekday == day).firstOrNull;
            if (workout == null) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(child: Text(labels[day - 1])),
                title: Text(tr('Nghỉ hoặc vận động nhẹ', 'Rest or light activity')),
              );
            }
            return ExpansionTile(
              tilePadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text(labels[day - 1])),
              title: Text(switch (workout.focus) {
                'upper' => tr('Thân trên', 'Upper body'),
                'lower' => tr('Thân dưới', 'Lower body'),
                _ => tr('Toàn thân', 'Full body'),
              }),
              subtitle: Text('${workout.sets} ${tr('hiệp', 'sets')} × ${workout.reps} ${tr('lần', 'reps')}'),
              children: [
                for (final exercise in workout.exercises)
                  ListTile(
                    dense: true,
                    title: Text(exercise.displayName),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ExercisesStepDetails(exercise: exercise))),
                  ),
              ],
            );
          }),
      ])),
      _section(tr('Gợi ý bữa ăn trong ngày', 'Daily meal ideas'), Column(children: [
        for (var i = 0; i < plan.meals.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text([tr('Sáng', 'Breakfast'), tr('Trưa', 'Lunch'), tr('Tối', 'Dinner')][i]),
            subtitle: Text(plan.meals[i].label(_vi)),
          ),
        Text(tr('Đây là ý tưởng món ăn, không phải thực đơn điều trị hoặc lượng calo được kê riêng.',
                'These are meal ideas, not a medical diet or a prescribed calorie target.'),
            style: TextStyle(color: TColor.gray, fontSize: 12)),
      ])),
      _section(tr('Nghỉ ngơi', 'Rest'), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('Gợi ý đi ngủ lúc ${_time(_preferences.bedtimeMinutes)}, thức dậy lúc ${_time(_preferences.wakeMinutes)}.',
                'Suggested bedtime: ${_time(_preferences.bedtimeMinutes)}; wake up: ${_time(_preferences.wakeMinutes)}.')),
        Text(tr('Điều chỉnh theo sinh hoạt và chất lượng giấc ngủ thực tế.',
                'Adjust this to your routine and actual sleep quality.'),
            style: TextStyle(color: TColor.gray, fontSize: 12)),
      ])),
      if (_preferences.needsProfessionalAdvice)
        _section(tr('Lưu ý sức khỏe', 'Health note'),
          Text(tr('Nếu có chấn thương hoặc bệnh lý, hãy hỏi chuyên gia trước khi áp dụng bài tập.',
                  'If you have an injury or medical condition, check with a professional before following the workouts.'))),
      Row(children: [
        TextButton(onPressed: () => setState(() => _preview = false), child: Text(tr('Chỉnh lại', 'Edit'))),
        const Spacer(),
        FilledButton(onPressed: _saving || catalog.isEmpty ? null : _save,
          child: Text(tr('Lưu kế hoạch', 'Save plan'))),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TColor.white,
    appBar: AppBar(
      backgroundColor: TColor.white,
      title: Text(tr('Kế hoạch của tôi', 'My plan')),
      automaticallyImplyLeading: !widget.onboarding,
      actions: widget.onboarding
          ? [TextButton(onPressed: _saving ? null : _skip, child: Text(tr('Để sau', 'Later')))]
          : null,
    ),
    body: SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (_error != null) Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(_error!, style: const TextStyle(color: Colors.red)),
        ),
        if (!_preview) _form() else FutureBuilder<List<Exercise>>(
          future: _catalog,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Column(children: [
                Text(tr('Không tải được danh sách bài tập.', 'Could not load exercises.')),
                TextButton(onPressed: () => setState(() => _catalog = ExerciseRepository.instance.all()),
                  child: Text(tr('Thử lại', 'Retry'))),
              ]);
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return _plan(snapshot.data!);
          },
        ),
      ]),
    )),
  );
}
