import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';

/// 居中展示空态说明。
class Empty extends StatelessWidget {
  const Empty(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(label, style: const TextStyle(color: muted)),
    ),
  );
}
