import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';

/// 展示图片列表并支持放大查看。
class PhotoStrip extends StatelessWidget {
  const PhotoStrip(this.images, {super.key});
  final List<String> images;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SizedBox(
        height: images.length == 1 ? 210 : 126,
        child: LayoutBuilder(
          builder: (context, constraints) => ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) => SizedBox(
              width: images.length == 1
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 8) / 2,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AppTapArea(
                  enableThrottle: false,
                  behavior: HitTestBehavior.deferToChild,
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (context) => Dialog(
                      child: InteractiveViewer(
                        child: Art(images[index], fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  child: Art(images[index]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
