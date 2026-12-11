import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';

/// 显示认证标记。
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.verified_outlined, size: 13, color: forest),
      SizedBox(width: 3),
      Text('已认证', style: TextStyle(color: forest, fontSize: 11)),
    ],
  );
}
