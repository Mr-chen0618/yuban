import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';

/// 对原稿精灵图应用窗口裁剪，避免重绘静态图标。
class FigmaSprite extends StatelessWidget {
  const FigmaSprite({
    required this.asset,
    required this.viewport,
    required this.spriteSize,
    required this.offset,
    this.circular = false,
    super.key,
  });

  final String asset;
  final double viewport;
  final Size spriteSize;
  final Offset offset;
  final bool circular;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: viewport,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(circular ? viewport / 2 : 0),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: offset.dx,
            top: offset.dy,
            width: spriteSize.width,
            height: spriteSize.height,
            child: Art(asset, fit: BoxFit.fill),
          ),
        ],
      ),
    ),
  );
}
