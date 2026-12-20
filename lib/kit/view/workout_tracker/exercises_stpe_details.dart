import '../../common/app_popup.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:readmore/readmore.dart';

import '../../../core/locale_mode.dart';
import '../../../data/api_service.dart';
import '../../../data/exercise.dart';
import '../../../data/exercise_video_repository.dart';
import '../../../features/pose/pose_rule.dart';
import '../../../features/pose/pose_screen.dart';
import '../../common/colo_extension.dart';
import '../../common_widget/countdown_sheet.dart';
import '../../common_widget/round_button.dart';
import '../../common_widget/step_detail_row.dart';
import 'exercise_video_player.dart';
import 'video_library_view.dart';

class ExercisesStepDetails extends StatefulWidget {
  final Exercise exercise;
  const ExercisesStepDetails({super.key, required this.exercise});

  @override
  State<ExercisesStepDetails> createState() => _ExercisesStepDetailsState();
}

class _ExercisesStepDetailsState extends State<ExercisesStepDetails> {
  Exercise get ex => widget.exercise;
  PoseRule? _rule;
  late Future<ExerciseVideo?> _video;
  int _reps = 12, _sets = 3;
  final _opened = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _video = ExerciseVideoRepository.instance.forExercise(ex);
    PoseRule.forExercise(ex.id).then((r) {
      if (mounted) setState(() => _rule = r);
    }).catchError((_) {});
  }

  /// Ưu tiên bước của luật pose; không có thì tách đoạn hướng dẫn theo câu (dữ liệu chỉ có đoạn văn).
  List<String> get _steps {
    final r = _rule;
    if (r != null && r.steps.isNotEmpty) return r.steps;
    final t = ex.displayInstructions;
    if (t == null || t.trim().isEmpty) return [];
    return t.trim().split(RegExp(r'(?<=[.!?])\s+')).where((x) => x.isNotEmpty).toList();
  }

  List get stepArr => [
        for (var i = 0; i < _steps.length; i++)
          {"no": '${i + 1}'.padLeft(2, '0'), "title": _steps[i], "detail": ""},
      ];

  /// Ước tính thô 0.5 kcal/lần, không phải số đo.
  int get _kcal => (_reps * _sets * 0.5).round();

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final l = context.l10n;
    final nav = Navigator.of(context);
    try {
      await ApiService.postWorkout(ex.id,
          reps: _reps, sets: _sets, durationSec: DateTime.now().difference(_opened).inSeconds);
      AppPopup.show(context, l.progSaved);
      nav.pop();
    } catch (_) {
      AppPopup.show(context, l.progSaveFailed);
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _picker(String label, int count, int initial, ValueChanged<int> onChanged) => Expanded(
        child: Column(children: [
          Text(label, style: TextStyle(color: TColor.gray, fontSize: 12)),
          SizedBox(
            height: 120,
            child: CupertinoPicker.builder(
              itemExtent: 40,
              scrollController: FixedExtentScrollController(initialItem: initial - 1),
              selectionOverlay: Container(
                decoration: BoxDecoration(
                  border: Border.symmetric(horizontal: BorderSide(color: TColor.gray.withValues(alpha: 0.2))),
                ),
              ),
              onSelectedItemChanged: (i) => onChanged(i + 1),
              childCount: count,
              itemBuilder: (context, i) => Center(
                child: Text('${i + 1}',
                    style: TextStyle(color: TColor.gray, fontSize: 24, fontWeight: FontWeight.w500)),
              ),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l = context.l10n;
    final h16 = TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(10)),
            child: Image.asset("assets/kit/img/closed_btn.png", width: 15, height: 15, fit: BoxFit.contain),
          ),
        ),
      ),
      backgroundColor: TColor.white,
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FutureBuilder<ExerciseVideo?>(
                future: _video,
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data != null) {
                    return ExerciseVideoPlayer(video: snapshot.data!);
                  }
                  final animationUrl = ex.animationUrl;
                  if (snapshot.connectionState == ConnectionState.done && animationUrl != null) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ColoredBox(
                          color: TColor.lightGray,
                          child: Image.network(
                            animationUrl.toString(),
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) => progress == null
                                ? child
                                : const Center(child: CircularProgressIndicator()),
                            errorBuilder: (context, error, stackTrace) => Center(
                              child: Text(l.progNoVideo, style: TextStyle(color: TColor.gray)),
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  return Container(
                    width: media.width,
                    height: media.width * 0.43,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: TColor.primaryG),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.fitness_center, size: 48, color: Colors.white),
                      const SizedBox(height: 8),
                      Text(snapshot.hasError
                          ? (Localizations.localeOf(context).languageCode == 'vi'
                              ? 'Không tải được video.' : 'Could not load video.')
                          : snapshot.connectionState != ConnectionState.done
                              ? (Localizations.localeOf(context).languageCode == 'vi'
                                  ? 'Đang tìm video...' : 'Finding video...')
                              : l.progNoVideo,
                          style: const TextStyle(color: Colors.white, fontSize: 12)),
                      if (snapshot.hasError)
                        TextButton(
                          onPressed: () => setState(() => _video = ExerciseVideoRepository.instance.forExercise(ex)),
                          child: Text(Localizations.localeOf(context).languageCode == 'vi' ? 'Thử lại' : 'Retry',
                              style: const TextStyle(color: Colors.white)),
                        )
                      else if (snapshot.connectionState == ConnectionState.done)
                        TextButton(
                          onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const VideoLibraryView())),
                          child: Text(Localizations.localeOf(context).languageCode == 'vi'
                              ? 'Xem thư viện video' : 'Browse video library',
                              style: const TextStyle(color: Colors.white)),
                        ),
                    ]),
                  );
                },
              ),
              const SizedBox(height: 15),
              Text(ex.displayName, style: h16),
              const SizedBox(height: 4),
              Text(l.progMuscleEquip(ex.displayTarget, ex.displayEquipment),
                  style: TextStyle(color: TColor.gray, fontSize: 12)),
              const SizedBox(height: 15),
              Text(l.kitWorkDescriptions, style: h16),
              const SizedBox(height: 4),
              ReadMoreText(
                ex.displayInstructions ?? '',
                trimLines: 4,
                colorClickableText: TColor.black,
                trimMode: TrimMode.Line,
                trimCollapsedText: l.kitWorkReadMore,
                trimExpandedText: l.kitWorkReadLess,
                style: TextStyle(color: TColor.gray, fontSize: 12),
                moreStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.kitWorkHowTo, style: h16),
                  Text(l.kitWorkSetsCount(stepArr.length), style: TextStyle(color: TColor.gray, fontSize: 12)),
                ],
              ),
              if (stepArr.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l.progNoSteps, style: TextStyle(color: TColor.gray, fontSize: 12)),
                ),
              ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: stepArr.length,
                itemBuilder: (context, index) => StepDetailRow(
                  sObj: stepArr[index] as Map,
                  isLast: index == stepArr.length - 1,
                ),
              ),
              Text(l.kitWorkCustomReps, style: h16),
              Row(children: [
                _picker(l.progSetsLabel, 10, _sets, (v) => setState(() => _sets = v)),
                _picker(l.progRepsLabel, 60, _reps, (v) => setState(() => _reps = v)),
              ]),
              Center(
                child: Text(l.progKcalEstimate(_kcal), style: TextStyle(color: TColor.gray, fontSize: 12)),
              ),
              const SizedBox(height: 10),
              // Chỉ bài có luật pose mới kiểm tra được bằng camera.
              if (_rule != null) ...[
                RoundButton(
                  title: l.progCheckCamera,
                  type: RoundButtonType.bgSGradient,
                  elevation: 0,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PoseScreen(
                        rule: _rule!,
                        onSubmit: (id, reps, sets, sec) =>
                            ApiService.postWorkout(id, reps: reps, sets: sets, durationSec: sec),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              RoundButton(
                title: l.kitActTimerTitle,
                type: RoundButtonType.bgSGradient,
                elevation: 0,
                onPressed: () => showCountdownSheet(context),
              ),
              const SizedBox(height: 10),
              RoundButton(title: l.kitWorkSave, elevation: 0, onPressed: _save),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
