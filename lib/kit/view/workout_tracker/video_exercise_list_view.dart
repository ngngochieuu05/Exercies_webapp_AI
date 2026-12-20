import 'package:material_ui/material_ui.dart';

import '../../../data/exercise.dart';
import '../../../data/exercise_repository.dart';
import '../../../data/exercise_video_repository.dart';
import '../../common/colo_extension.dart';
import 'exercises_stpe_details.dart';

/// Shows catalog exercises that have an MP4 or an animation GIF.
class VideoExerciseListView extends StatefulWidget {
  const VideoExerciseListView({super.key});

  @override
  State<VideoExerciseListView> createState() => _VideoExerciseListViewState();
}

class _VideoExerciseListViewState extends State<VideoExerciseListView> {
  late Future<List<Exercise>> _exercises = ExerciseRepository.instance.all();
  String _query = '';

  bool get _vi => Localizations.localeOf(context).languageCode == 'vi';
  String _text(String vi, String en) => _vi ? vi : en;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: TColor.white,
        appBar: AppBar(
          backgroundColor: TColor.white,
          title: Text(_text('Bài tập có minh họa', 'Illustrated exercises')),
        ),
        body: FutureBuilder<List<Exercise>>(
          future: _exercises,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(() => _exercises = ExerciseRepository.instance.all()),
                  child: Text(_text('Không tải được bài tập · Thử lại', 'Could not load exercises · Retry')),
                ),
              );
            }
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final all = snapshot.data!;
            final available = all.where((exercise) =>
                ExerciseVideoRepository.hasVideoFor(exercise) || exercise.animationUrl != null).toList();
            final query = _query.trim().toLowerCase();
            final shown = available.where((exercise) =>
                query.isEmpty ||
                exercise.name.toLowerCase().contains(query) ||
                exercise.displayName.toLowerCase().contains(query)).toList();
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_text('${available.length}/${all.length} bài có video hoặc GIF',
                          '${available.length}/${all.length} exercises have MP4 or GIF'),
                          style: TextStyle(color: TColor.gray)),
                      const SizedBox(height: 12),
                      TextField(
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: _text('Tìm tên bài tập', 'Search exercises'),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) => setState(() => _query = value),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: shown.isEmpty
                      ? Center(child: Text(_text('Không tìm thấy bài có minh họa.', 'No matching illustrated exercises.')))
                      : ListView.builder(
                          itemCount: shown.length,
                          itemBuilder: (context, index) {
                            final exercise = shown[index];
                            return ListTile(
                              leading: Icon(ExerciseVideoRepository.hasVideoFor(exercise)
                                  ? Icons.play_circle_outline : Icons.gif_box_outlined),
                              title: Text(exercise.displayName),
                              subtitle: Text('${exercise.displayTarget} · ${exercise.displayEquipment}'),
                              onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => ExercisesStepDetails(exercise: exercise))),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      );
}
