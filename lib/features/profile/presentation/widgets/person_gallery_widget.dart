import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';

/// 搭子资料首屏的全幅相册、缩略图与图上导航。
class PersonGallery extends StatefulWidget {
  const PersonGallery({
    required this.photos,
    required this.labels,
    required this.onMore,
    this.coverHeight = 330,
    this.showThumbnails = true,
    this.showNavigation = true,
    super.key,
  });

  final List<String> photos;
  final List<String> labels;
  final VoidCallback onMore;
  final double coverHeight;
  final bool showThumbnails;
  final bool showNavigation;

  @override
  State<PersonGallery> createState() => _PersonGalleryState();
}

class _PersonGalleryState extends State<PersonGallery> {
  int _selected = 0;

  @override
  void didUpdateWidget(covariant PersonGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected >= widget.photos.length) _selected = 0;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = (constraints.maxWidth / 375).clamp(.8, 1.2);
      return SizedBox(
        height: widget.coverHeight * scale,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 主图以同一个相册索引与缩略图同步。
            ColoredBox(
              color: const Color(0xff18372a),
              child: widget.photos.isEmpty
                  ? null
                  : Art(widget.photos[_selected]),
            ),
            // 缩略图支持实际切换，选中项描边和无障碍状态一致。
            if (widget.showThumbnails && widget.photos.isNotEmpty)
              Positioned(
                left: 13 * scale,
                bottom: 24 * scale,
                right: 13 * scale,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 7 * scale,
                    children: [
                      for (var i = 0; i < widget.photos.length; i++)
                        Semantics(
                          label: i < widget.labels.length
                              ? widget.labels[i]
                              : '照片 ${i + 1}',
                          button: true,
                          selected: _selected == i,
                          child: AppTapArea(
                            onTap: () => setState(() => _selected = i),
                            child: Container(
                              width: 43 * scale,
                              height: 43 * scale,
                              padding: EdgeInsets.all(1.5 * scale),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(7 * scale),
                                border: Border.all(
                                  color: _selected == i
                                      ? Colors.white
                                      : Colors.transparent,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5 * scale),
                                child: Art(widget.photos[i]),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (widget.showNavigation)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: PersonGalleryNavigation(onMore: widget.onMore),
              ),
          ],
        ),
      );
    },
  );
}

/// 在状态栏安全区下方展示封面返回和更多入口。
class PersonGalleryNavigation extends StatelessWidget {
  const PersonGalleryNavigation({required this.onMore, super.key});

  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = (constraints.maxWidth / 375).clamp(.8, 1.2);
      return Padding(
        padding: EdgeInsets.fromLTRB(
          16 * scale,
          MediaQuery.paddingOf(context).top + 8 * scale,
          16 * scale,
          0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox.square(
              dimension: 36,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: '返回',
                onPressed: () => Navigator.maybePop(context),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0x5915241f),
                ),
                icon: const DesignIcon(
                  'profile_header_other',
                  size: 36,
                  height: 20,
                ),
              ),
            ),
            SizedBox.square(
              dimension: 36,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: '更多',
                onPressed: onMore,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0x5915241f),
                ),
                icon: const DesignIcon('profile_header_more', size: 28),
              ),
            ),
          ],
        ),
      );
    },
  );
}
