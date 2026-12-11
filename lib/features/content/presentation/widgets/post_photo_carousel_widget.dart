import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';

/// 呈现动态原稿的全宽配图及从滑动位置派生的计数。
class PostPhotoCarousel extends StatefulWidget {
  const PostPhotoCarousel(this.images, {super.key});
  final List<String> images;

  @override
  State<PostPhotoCarousel> createState() => _PostPhotoCarouselState();
}

class _PostPhotoCarouselState extends State<PostPhotoCarousel> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 375 / 329,
    child: Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: widget.images.length,
          onPageChanged: (index) => setState(() => _index = index),
          itemBuilder: (context, index) {
            final image = widget.images[index];
            return AppTapArea(
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => Dialog(
                  child: InteractiveViewer(
                    child: Art(image, fit: BoxFit.contain),
                  ),
                ),
              ),
              child: Art(image),
            );
          },
        ),
        if (widget.images.length > 1)
          Positioned(
            top: 10,
            right: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xb6152720),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  '${_index.clamp(0, widget.images.length - 1) + 1} / ${widget.images.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
