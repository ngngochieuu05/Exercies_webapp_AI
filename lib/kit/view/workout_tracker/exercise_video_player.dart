import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/exercise_video_repository.dart';

class ExerciseVideoPlayer extends StatefulWidget {
  const ExerciseVideoPlayer({super.key, required this.video});
  final ExerciseVideo video;

  @override
  State<ExerciseVideoPlayer> createState() => _ExerciseVideoPlayerState();
}

class _ExerciseVideoPlayerState extends State<ExerciseVideoPlayer> with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;
  int _generation = 0;

  bool get _vi => Localizations.localeOf(context).languageCode == 'vi';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  @override
  void didUpdateWidget(covariant ExerciseVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.url != widget.video.url) _open();
  }

  void _open() {
    final generation = ++_generation;
    final previous = _controller;
    final controller = VideoPlayerController.networkUrl(widget.video.url);
    _controller = controller;
    _ready = false;
    _failed = false;
    previous?.dispose();
    controller.initialize().then((_) async {
      if (!mounted || generation != _generation) return;
      await controller.setLooping(true);
      if (mounted && generation == _generation) setState(() => _ready = true);
    }).catchError((Object _) {
      if (mounted && generation == _generation) setState(() => _failed = true);
    });
  }

  void _retry() => setState(_open);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _controller?.pause();
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
      aspectRatio: _ready && controller != null ? controller.value.aspectRatio : 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(
          color: Colors.black,
          child: _failed
              ? Center(child: TextButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: Text(_vi ? 'Không tải được video · Thử lại' : 'Video unavailable · Retry',
                      style: const TextStyle(color: Colors.white)),
                ))
              : !_ready || controller == null
                  ? const Center(child: CircularProgressIndicator())
                  : ValueListenableBuilder<VideoPlayerValue>(
                      valueListenable: controller,
                      builder: (context, value, _) => InkWell(
                        onTap: () => value.isPlaying ? controller.pause() : controller.play(),
                        child: Stack(
                          fit: StackFit.expand,
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(controller),
                            if (value.hasError)
                              Center(child: TextButton(
                                onPressed: _retry,
                                child: Text(_vi ? 'Lỗi phát video · Thử lại' : 'Playback error · Retry',
                                    style: const TextStyle(color: Colors.white)),
                              ))
                            else if (!value.isPlaying)
                              const Center(child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white)),
                            if (value.isBuffering)
                              const Center(child: CircularProgressIndicator()),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
        ),
        if (widget.video.requiresYMoveCredit)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => launchUrl(Uri.parse('https://ymove.app/exercise-api')),
              child: Text(_vi ? 'Video bài tập: Your Move · ymove.app' : 'Exercise video by Your Move · ymove.app',
                style: const TextStyle(fontSize: 12)),
            ),
          ),
      ],
    );
  }
}
