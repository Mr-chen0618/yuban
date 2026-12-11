import 'package:flutter/material.dart';

import '../../../app/theme/community_colors.dart';
import '../gestures/figma_gradient_action_widget.dart';
import '../images/design_icon_widget.dart';
import '../images/local_art_widget.dart';
import 'app_scaffold.dart';

/// 通用全屏表单选择框架，呈现原稿图标、进度与底部确认动作。
class FigmaSelectorLayout extends StatelessWidget {
  const FigmaSelectorLayout({
    required this.title,
    required this.iconOffset,
    required this.child,
    required this.onConfirm,
    this.isCalendar = false,
    super.key,
  });

  final String title;
  final Offset iconOffset;
  final Widget child;
  final VoidCallback? onConfirm;
  final bool isCalendar;

  @override
  Widget build(BuildContext context) => AppScaffold(
    isAppBar: false,
    scaffoldBackgroundColor: paper,
    body: Stack(
      fit: StackFit.expand,
      children: [
        const Art('page_background.png'),
        SafeArea(
          child: Column(
            children: [
              // 标题与内容可独立滚动，确认按钮固定在动态安全区上方。
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                  children: [
                    _buildNavigation(context),
                    const SizedBox(height: 13),
                    _buildIcon(),
                    SizedBox(
                      height: 47,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xff18231d),
                            fontSize: 18,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    // 白色圆角框承载筛选项或日期滚轮。
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 9,
                      ),
                      child: child,
                    ),
                  ],
                ),
              ),
              _buildConfirm(),
            ],
          ),
        ),
      ],
    ),
  );

  /// 采用原稿的图标返回和五点进度标记。
  Widget _buildNavigation(BuildContext context) => SizedBox(
    height: 38,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            for (var index = 0; index < 5; index++)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: index == 0
                      ? const Color(0xff1f2b25)
                      : const Color(0xffe1e5e3),
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: 4),
              ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 36,
            height: 38,
            child: IconButton(
              tooltip: '返回',
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.maybePop(context),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xa8ffffff),
              ),
              icon: const DesignIcon('selector_back_icon', size: 20),
            ),
          ),
        ),
      ],
    ),
  );

  /// 保留 Figma 原始组合图，并取正确的 40 点图标视窗。
  Widget _buildIcon() => Center(
    child: Container(
      width: 49,
      height: 49,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xb8ffffff),
        borderRadius: BorderRadius.circular(17),
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Stack(
          children: [
            Positioned(
              left: iconOffset.dx,
              top: iconOffset.dy,
              width: 177.391,
              height: 88.688,
              child: const Art('selector_header_icons_sprite.png'),
            ),
          ],
        ),
      ),
    ),
  );

  /// 原稿渐变确认按钮，日期选择留出额外触控间距。
  Widget _buildConfirm() => Padding(
    padding: EdgeInsets.fromLTRB(14, 0, 14, isCalendar ? 23 : 0),
    child: FigmaGradientAction('确认', onConfirm),
  );
}
