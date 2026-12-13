import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';

/// 附近搭子画板中的兴趣横条、头像和可打开的图库。
class NearbyProfileCard extends StatelessWidget {
  const NearbyProfileCard({
    required this.profile,
    required this.onOpen,
    required this.onInvite,
    super.key,
  });

  final Profile profile;
  final VoidCallback onOpen;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final showcase = profile.showcase;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xffdef7d8), Color(0xffcaf8e9)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 每张人物卡保留独立的兴趣条。
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 7, 14, 8),
            child: Row(
              spacing: 7,
              children: [
                const DesignIcon('nearby_interest_icon', size: 18, height: 16),
                Expanded(
                  child: Text(
                    profile.tags.isEmpty
                        ? 'Ta的兴趣：暂无'
                        : 'Ta的兴趣：${profile.tags.join('、')}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xff666666),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // 昵称和缩略图关联同一个用户 ID。
          Container(
            padding: const EdgeInsets.fromLTRB(9, 9, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 9,
              children: [
                _buildAvatar(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppTapArea(
                              onTap: onOpen,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 3,
                                children: [
                                  Text(
                                    profile.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xff333333),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  _buildTraits(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          AppTapArea(
                            onTap: onInvite,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xff12ffc0),
                                    Color(0xff15ff48),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              child: const Text(
                                '发起邀请',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (showcase?.nearbyGallery.isNotEmpty == true)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final width = ((constraints.maxWidth - 8) / 3)
                                .clamp(0.0, 68.0);
                            return Row(
                              spacing: 4,
                              children: [
                                for (final photo
                                    in showcase!.nearbyGallery.take(3))
                                  AppTapArea(
                                    onTap: () => showDialog<void>(
                                      context: context,
                                      builder: (context) => Dialog(
                                        child: InteractiveViewer(
                                          child: Art(
                                            photo,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: width,
                                        height: 78,
                                        child: Art(photo),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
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
  }

  /// 展示附近资料头像，点击打开同一用户的个人资料。
  Widget _buildAvatar() {
    final cover = profile.showcase?.nearbyAvatar;
    return AppTapArea(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          color: Color(0xffe8eee9),
          shape: BoxShape.circle,
        ),
        child: Avatar(
          cover == null || cover.isEmpty
              ? profile
              : profile.copyWith(photo: cover),
          size: 58,
        ),
      ),
    );
  }

  /// 年龄等公开资料没有录入时不显示模拟值。
  Widget _buildTraits() {
    final showcase = profile.showcase;
    final secondary = [
      if (showcase?.statureLabel.isNotEmpty == true) showcase!.statureLabel,
      profile.city.split(' · ').first,
    ].join('｜');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showcase?.ageLabel.isNotEmpty == true) ...[
          const DesignIcon('nearby_traits_icon', size: 13),
          Text(
            showcase!.ageLabel,
            style: const TextStyle(fontSize: 11, color: Color(0xffff4288)),
          ),
          const SizedBox(width: 2),
        ],
        Flexible(
          child: Text(
            secondary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xff999999)),
          ),
        ),
      ],
    );
  }
}
