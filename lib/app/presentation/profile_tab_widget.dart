import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 个人中心 Tab 的双层图标与选中状态。
class ProfileTabWidget extends StatelessWidget {
  const ProfileTabWidget({this.active = false, super.key});
  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 28,
    child: Stack(
      alignment: Alignment.topCenter,
      children: [
        if (active)
          const Positioned(
            top: 4,
            // 底部提交操作。
            bottom: 4,
            child: CircleAvatar(radius: 10, backgroundColor: Color(0xff38ff8c)),
          ),
        Positioned(
          top: 2,
          child: SvgPicture.asset(
            'assets/community/tab_profile_head.svg',
            width: 10,
            height: 11,
          ),
        ),
        Positioned(
          bottom: 2,
          child: SvgPicture.asset(
            'assets/community/tab_profile_body.svg',
            width: 22,
            height: 12,
          ),
        ),
      ],
    ),
  );
}
