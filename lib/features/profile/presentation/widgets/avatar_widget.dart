import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';

/// 显示个人头像及缺图占位。
class Avatar extends StatelessWidget {
  const Avatar(this.profile, {this.size = 44, super.key});
  final Profile? profile;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipOval(
      child: (profile?.photo.isNotEmpty ?? false)
          ? Art(profile!.photo)
          : const ColoredBox(
              color: pale,
              child: Icon(Icons.person_outline, color: forest),
            ),
    ),
  );
}
