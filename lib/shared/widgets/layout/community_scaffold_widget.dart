import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/app_scaffold.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/text/app_text.dart';

/// 共享业务页面的背景、安全区和底部操作。
class CommunityPage extends StatelessWidget {
  const CommunityPage({
    this.title,
    this.actions = const [],
    required this.child,
    this.bottom,
    this.wallpaper = true,
    this.useTranslucentHeader = false,
    super.key,
  });
  final String? title;
  final Widget child;
  final Widget? bottom;
  final List<Widget> actions;
  final bool wallpaper;
  final bool useTranslucentHeader;

  // 保留重构前的原生导航栏高度及安全区逻辑像素。
  static const double _toolbarHeight = 48;
  static const EdgeInsets _bottomInsets = EdgeInsets.fromLTRB(16, 6, 16, 10);

  @override
  Widget build(BuildContext context) => useTranslucentHeader
      ? _buildTranslucentHeader(context)
      : AppScaffold(
          scaffoldBackgroundColor: paper,
          isAppBar: false,
          appBarOverride: title == null
              ? null
              : AppBar(
                  title: AppText(
                    title!,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  centerTitle: true,
                  backgroundColor: paper,
                  foregroundColor: ink,
                  scrolledUnderElevation: 0,
                  toolbarHeight: _toolbarHeight,
                  actions: actions,
                ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (wallpaper) const Art('page_background.png'),
              SafeArea(
                top: title == null,
                bottom: bottom == null,
                child: child,
              ),
            ],
          ),
          scaffoldBottomNavigationBar: bottom == null
              ? null
              : SafeArea(top: false, minimum: _bottomInsets, child: bottom!),
        );

  /// 原稿中背景渐变延伸到导航区的页面使用独立透明头部。
  Widget _buildTranslucentHeader(BuildContext context) => AppScaffold(
    isAppBar: false,
    scaffoldBackgroundColor: paper,
    body: Stack(
      fit: StackFit.expand,
      children: [
        if (wallpaper) const Art('page_background.png'),
        SafeArea(
          bottom: bottom == null,
          child: Column(
            children: [
              if (title != null)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AppText(
                        title!,
                        style: const TextStyle(
                          fontSize: 17,
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (Navigator.canPop(context))
                        Positioned(
                          left: 16,
                          child: SizedBox.square(
                            dimension: 36,
                            child: BackButton(
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0x99ffffff),
                              ),
                            ),
                          ),
                        ),
                      if (actions.isNotEmpty)
                        Positioned(right: 12, child: Row(children: actions)),
                    ],
                  ),
                ),
              Expanded(child: child),
            ],
          ),
        ),
      ],
    ),
    scaffoldBottomNavigationBar: bottom == null
        ? null
        : SafeArea(top: false, minimum: _bottomInsets, child: bottom!),
  );
}
