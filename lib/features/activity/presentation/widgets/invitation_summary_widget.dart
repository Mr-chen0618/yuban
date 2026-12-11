import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';

/// 邀请卡中可复用的活动信息和选中状态。
class InvitationSummary extends StatelessWidget {
  const InvitationSummary({
    required this.entry,
    required this.author,
    this.showImage = false,
    this.selected,
    this.onTap,
    super.key,
  });

  final Entry entry;
  final Profile? author;
  final bool showImage;
  final bool? selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppTapArea(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xfff2f6f3),
        borderRadius: BorderRadius.circular(13),
        border: selected == null
            ? null
            : Border.all(color: selected! ? forest : const Color(0xffe0e9e3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 9,
        children: [
          if (showImage && entry.images.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: 68,
                child: Art(
                  entry.id == 'exhibit'
                      ? 'profile_breeze_exhibit.png'
                      : entry.images.first,
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ink,
                    fontSize: 14,
                  ),
                ),
                _buildLine(
                  const DesignIcon('profile_activity_clock', size: 12),
                  readableDate(entry.time),
                ),
                _buildLine(
                  const DesignIcon('profile_activity_location', size: 12),
                  entry.place,
                ),
                _buildLine(
                  Avatar(author, size: 15),
                  '${author?.name ?? '用户'} 发起',
                ),
              ],
            ),
          ),
          if (selected != null)
            Padding(
              padding: const EdgeInsets.only(top: 26),
              child: Icon(
                selected!
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected! ? forest : const Color(0xff91afa2),
                size: 17,
              ),
            ),
        ],
      ),
    ),
  );

  Widget _buildLine(Widget icon, String value) => Row(
    spacing: 4,
    children: [
      icon,
      Expanded(
        child: Text(value, style: const TextStyle(fontSize: 12, color: muted)),
      ),
    ],
  );
}
