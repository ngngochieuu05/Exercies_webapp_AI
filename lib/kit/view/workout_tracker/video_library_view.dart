import 'package:material_ui/material_ui.dart';

import '../../../data/exercise_video_repository.dart';
import '../../common/colo_extension.dart';
import 'exercise_video_player.dart';

class VideoLibraryView extends StatefulWidget {
  const VideoLibraryView({super.key});

  @override
  State<VideoLibraryView> createState() => _VideoLibraryViewState();
}

class _VideoLibraryViewState extends State<VideoLibraryView> {
  late Future<List<ExerciseVideo>> _videos = ExerciseVideoRepository.instance.all();
  String _query = '';

  bool get _vi => Localizations.localeOf(context).languageCode == 'vi';
  String tr(String vi, String en) => _vi ? vi : en;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TColor.white,
    appBar: AppBar(
      backgroundColor: TColor.white,
      title: Text(tr('Video bài tập', 'Exercise videos')),
    ),
    body: FutureBuilder<List<ExerciseVideo>>(
      future: _videos,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(tr('Không tải được thư viện video. Kiểm tra kết nối mạng.',
                'Could not load videos. Check your connection.')),
            TextButton(
              onPressed: () => setState(() => _videos = ExerciseVideoRepository.instance.all()),
              child: Text(tr('Thử lại', 'Retry')),
            ),
          ]));
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final all = snapshot.data!;
        final languageCode = Localizations.localeOf(context).languageCode;
        final query = _query.trim().toLowerCase();
        final shown = [
          for (final video in all)
            if (query.isEmpty ||
                video.name.toLowerCase().contains(query) ||
                video.nameFor(languageCode).toLowerCase().contains(query) ||
                video.primaryMuscle.toLowerCase().contains(query) ||
                video.muscleFor(languageCode).toLowerCase().contains(query) ||
                video.equipment.any((e) => e.toLowerCase().contains(query)) ||
                video.equipmentFor(languageCode).any((e) => e.toLowerCase().contains(query)))
              video,
        ];
        return Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('${all.length} video MP4 · cần kết nối mạng',
                      '${all.length} MP4 videos · internet required'),
                  style: TextStyle(color: TColor.gray)),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: tr('Tìm theo tên, nhóm cơ hoặc dụng cụ', 'Search name, muscle or equipment'),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ]),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(child: Text(tr('Không tìm thấy bài tập.', 'No exercises found.')))
                : ListView.separated(
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final video = shown[index];
                      return ListTile(
                        leading: const Icon(Icons.play_circle_outline),
                        title: Text(video.nameFor(languageCode)),
                        subtitle: Text('${video.muscleFor(languageCode)} · ${video.equipmentFor(languageCode).join(', ')}'),
                        onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => VideoDetailView(video: video))),
                      );
                    },
                  ),
          ),
        ]);
      },
    ),
  );
}

class VideoDetailView extends StatelessWidget {
  const VideoDetailView({super.key, required this.video});
  final ExerciseVideo video;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final vi = languageCode == 'vi';
    return Scaffold(
      backgroundColor: TColor.white,
      appBar: AppBar(backgroundColor: TColor.white, title: Text(video.nameFor(languageCode))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ExerciseVideoPlayer(video: video),
          const SizedBox(height: 16),
          Text(video.nameFor(languageCode), style: TextStyle(color: TColor.black, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('${video.muscleFor(languageCode)} · ${video.equipmentFor(languageCode).join(', ')} · ${video.levelFor(languageCode)}',
              style: TextStyle(color: TColor.gray)),
          const SizedBox(height: 16),
          Text(vi ? 'Lưu ý động tác' : 'Form cues',
              style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
          for (final cue in video.cuesFor(languageCode))
            Padding(padding: const EdgeInsets.only(top: 8), child: Text('• $cue')),
          const SizedBox(height: 24),
          if (!video.requiresYMoveCredit)
            Text('Video: namnq/workout-free-videos · CC0 1.0',
                style: TextStyle(color: TColor.gray, fontSize: 12)),
        ]),
      ),
    );
  }
}
