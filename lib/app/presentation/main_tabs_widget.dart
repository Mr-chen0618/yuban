import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/login_access.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/discover/presentation/pages/discover_page.dart';
import 'package:flutter_ios_youbanliao2/features/home/presentation/pages/home_page.dart';
import 'package:flutter_ios_youbanliao2/features/message/presentation/pages/messages_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/mine_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/app_scaffold.dart';

import 'profile_tab_widget.dart';

/// 组合四个主入口并保留各 Tab 状态。
class CommunityTabs extends StatefulWidget {
  const CommunityTabs({required this.isSignedIn, super.key});

  final bool isSignedIn;

  @override
  State<CommunityTabs> createState() => _CommunityTabsState();
}

/// 保留四个入口的当前选中位置。
class _CommunityTabsState extends State<CommunityTabs> {
  static const _firstAccountTab = 2;
  int _index = 0;

  @override
  void didUpdateWidget(covariant CommunityTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSignedIn && !widget.isSignedIn) _index = 0;
  }

  /// 消息和我的需要登录，取消时留在原 Tab。
  Future<void> _selectTab(int index) async {
    if (index >= _firstAccountTab && !widget.isSignedIn) {
      final signedIn = await openLogin(context);
      if (signedIn != true || !mounted) return;
    }
    setState(() => _index = index);
  }

  // 主入口保活及底部导航。
  @override
  Widget build(BuildContext context) => AppScaffold(
    isAppBar: false,
    scaffoldBackgroundColor: paper,
    body: Stack(
      fit: StackFit.expand,
      children: [
        const Art('page_background.png'),
        SafeArea(
          // 底部安全区由导航栏处理。
          bottom: false,
          child: IndexedStack(
            index: _index,
            children: [
              const HomeView(),
              DiscoverView(isActive: _index == 1),
              if (widget.isSignedIn) ...[
                const MessagesView(),
                const MineView(),
              ],
            ],
          ),
        ),
      ],
    ),
    scaffoldBottomNavigationBar: BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: forest,
      unselectedItemColor: muted,
      currentIndex: _index,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      onTap: _selectTab,
      items: const [
        BottomNavigationBarItem(
          icon: DesignIcon('tab_home_off', size: 28),
          activeIcon: DesignIcon('tab_home_on', size: 28),
          label: '首页',
        ),
        BottomNavigationBarItem(
          icon: DesignIcon('tab_discover_off', size: 28),
          activeIcon: DesignIcon('tab_discover_on', size: 28),
          label: '发现',
        ),
        BottomNavigationBarItem(
          icon: DesignIcon('tab_message_off', size: 28),
          activeIcon: DesignIcon('tab_message_on', size: 28),
          label: '消息',
        ),
        BottomNavigationBarItem(
          icon: ProfileTabWidget(),
          activeIcon: ProfileTabWidget(active: true),
          label: '我的',
        ),
      ],
    ),
  );
}
