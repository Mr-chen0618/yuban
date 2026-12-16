import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// 展示推荐视频封面，仅在当前页创建播放器。
class RecommendedVideo extends StatelessWidget {
  const RecommendedVideo({
    super.key,
    required this.assetPath,
    required this.isActive,
  });

  final String assetPath;
  final bool isActive;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('$assetPath.jpg', fit: BoxFit.cover),
      if (isActive) _ActiveVideo(assetPath: '$assetPath.mp4'),
    ],
  );
}

/// 管理当前视频的播放和释放。
class _ActiveVideo extends StatefulWidget {
  const _ActiveVideo({required this.assetPath});

  final String assetPath;

  @override
  State<_ActiveVideo> createState() => _ActiveVideoState();
}

class _ActiveVideoState extends State<_ActiveVideo> {
  late final _controller = VideoPlayerController.asset(widget.assetPath);
  late final _ready = _prepare();

  /// 初始化静音循环播放，离开页面时停止后续操作。
  Future<void> _prepare() async {
    await _controller.initialize();
    if (!mounted) return;
    await _controller.setLooping(true);
    if (!mounted) return;
    await _controller.setVolume(0);
    if (!mounted) return;
    await _controller.play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Center(child: Chip(label: Text('视频暂时无法播放')));
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const SizedBox.shrink();
      }
      return ValueListenableBuilder(
        valueListenable: _controller,
        child: ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox.fromSize(
              size: _controller.value.size,
              child: VideoPlayer(_controller),
            ),
          ),
        ),
        builder: (context, value, video) => Semantics(
          button: true,
          label: value.isPlaying ? '暂停视频' : '继续播放视频',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: value.isPlaying ? _controller.pause : _controller.play,
            child: Stack(
              fit: StackFit.expand,
              children: [
                video!,
                if (!value.isPlaying)
                  const Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
