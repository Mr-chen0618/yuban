import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';

/// 渲染现有主操作和次级操作样式。
class Primary extends StatelessWidget {
  const Primary(
    this.label,
    this.onPressed, {
    this.secondary = false,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: secondary ? pale : accent,
      foregroundColor: const Color(0xff10271d),
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      textStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
    child: Text(label),
  );
}
