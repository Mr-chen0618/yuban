import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';

/// 展示活动封面和报名操作。
class ActivityPoster extends StatelessWidget {
  const ActivityPoster(
    this.entry, {
    required this.onTap,
    required this.join,
    required this.joined,
    required this.count,
    super.key,
  });
  final Entry entry;
  final VoidCallback onTap;
  final VoidCallback? join;
  final bool joined;
  final int count;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Art(entry.images.firstOrNull ?? ''),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Color(0xc9000000)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [.36, 1],
            ),
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            splashFactory: NoSplash.splashFactory,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: const BoxDecoration(
              color: Color(0xeaffffff),
              borderRadius: BorderRadius.only(bottomRight: Radius.circular(10)),
            ),
            child: Text(
              '${entry.category}搭子',
              style: const TextStyle(fontSize: 10, color: ink),
            ),
          ),
        ),
        Positioned(
          left: 8,
          right: 8,
          bottom: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onTap,
                child: Text(
                  entry.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              _info(Icons.place_outlined, entry.place),
              _info(Icons.schedule, readableDate(entry.time)),
              const SizedBox(height: 6),
              Container(
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .25),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          '$count人已参与',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                    if (join != null)
                      InkWell(
                        onTap: join,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xff38ff8c),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!joined)
                                const DesignIcon('home_join', size: 14),
                              if (!joined) const SizedBox(width: 3),
                              Text(
                                joined ? '已报名' : '报名',
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _info(IconData icon, String text) => Row(
    children: [
      Icon(icon, color: Colors.white, size: 13),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10, color: Colors.white),
        ),
      ),
    ],
  );
}
