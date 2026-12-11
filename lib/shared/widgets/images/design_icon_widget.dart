import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 以指定尺寸使用原稿图标。
class DesignIcon extends StatelessWidget {
  const DesignIcon(this.name, {this.size, this.height, super.key});
  final String name;
  final double? size;
  final double? height;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/community/$name.svg',
    width: size,
    height: height ?? size,
  );
}
