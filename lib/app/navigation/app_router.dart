import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/pages/entry_detail_page.dart';
import 'package:flutter_ios_youbanliao2/features/message/presentation/pages/chat_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/person_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';

import 'app_navigator.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '';
    if (name.startsWith('entry/')) {
      return _pageRoute(settings, EntryDetail(name.substring(6)));
    }
    if (name.startsWith('person/')) {
      return _pageRoute(settings, PersonPage(name.substring(7)));
    }
    if (name.startsWith('chat/')) {
      return _pageRoute(settings, ChatPage(name.substring(5)));
    }
    return _pageRoute(
      settings,
      const CommunityPage(
        title: '页面不可用',
        child: Center(child: Text('该页面不存在或已失效')),
      ),
    );
  }

  static PageRoute<T> _pageRoute<T>(RouteSettings settings, Widget page) {
    return AppPageRoute<T>(builder: (_) => page, settings: settings);
  }
}
