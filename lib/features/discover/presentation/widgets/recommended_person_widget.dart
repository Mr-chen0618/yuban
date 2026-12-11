import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';

/// 沿用发现推荐的全幅封面、右侧互动栏和下方人物简介。
class RecommendedPerson extends StatelessWidget {
  const RecommendedPerson({
    required this.person,
    required this.cover,
    required this.followed,
    required this.onLike,
    required this.onOpen,
    super.key,
  });

  final Profile person;
  final String cover;
  final bool followed;
  final VoidCallback onLike;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Art(cover),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xb3000000),
              Colors.transparent,
              Colors.transparent,
              Color(0x99000000),
            ],
            stops: [0, .21, .56, 1],
          ),
        ),
      ),
      // 图上人物头像、在线标记和两个独立互动。
      Align(
        alignment: const Alignment(.96, .49),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTapArea(onTap: onOpen, child: _buildAvatar()),
            const SizedBox(height: 23),
            _buildAction(
              followed ? '已喜欢' : '喜欢',
              followed ? 'discover_like_on_icon' : 'discover_like_outline_icon',
              onLike,
            ),
            const SizedBox(height: 17),
            _buildAction('查看主页', 'discover_profile_icon', onOpen),
          ],
        ),
      ),
      // 名称和简介来自当前推荐对象。
      Positioned(
        left: 16,
        right: 16,
        bottom: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              person.name,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              person.bio,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Color(0xb3ffffff)),
            ),
          ],
        ),
      ),
    ],
  );

  /// 在线标记悬在头像的下边缘。
  Widget _buildAvatar() => SizedBox(
    width: 56,
    height: 66,
    child: Stack(
      alignment: Alignment.topCenter,
      children: [
        const CircleAvatar(radius: 28, backgroundColor: Colors.white),
        Positioned(top: 2, child: Avatar(person, size: 52)),
        if (person.online)
          Positioned(
            bottom: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x99000000),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DesignIcon('discover_online_icon', size: 7),
                    SizedBox(width: 2),
                    Text(
                      '在线',
                      style: TextStyle(fontSize: 9, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );

  /// 保留原稿图标并让图标与标签同属一个可点击区域。
  Widget _buildAction(String label, String icon, VoidCallback onTap) =>
      AppTapArea(
        onTap: onTap,
        child: SizedBox(
          width: 62,
          height: 60,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 5,
            children: [
              SizedBox.square(
                dimension: 34,
                child: Art('$icon.png', fit: BoxFit.contain),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ),
      );
}
