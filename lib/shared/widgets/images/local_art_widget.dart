import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/app_image.dart';

/// 显示应用内图片及缺图占位。
class Art extends StatelessWidget {
  const Art(this.name, {this.fit = BoxFit.cover, super.key});
  final String name;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (name.isEmpty) return const ColoredBox(color: pale);
    const fallback = ColoredBox(color: pale);
    return AppImage(
      src: name.startsWith('/') ? null : 'assets/community/$name',
      file: name.startsWith('/') ? File(name) : null,
      fit: fit,
      errorWidget: fallback,
    );
  }
}
