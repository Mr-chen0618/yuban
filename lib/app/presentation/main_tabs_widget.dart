import 'package:flutter/material.dart';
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
  const CommunityTabs({super.key});
  @override
  State<CommunityTabs> createState() => _CommunityTabsState();
}

/// 保留四个入口的当前选中位置。
class _CommunityTabsState extends State<CommunityTabs> {
  int _index = 0;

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
              const MessagesView(),
              const MineView(),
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
      onTap: (value) => setState(() => _index = value),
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
