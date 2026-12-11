import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/pages/entry_detail_page.dart';
import 'package:flutter_ios_youbanliao2/features/message/presentation/pages/chat_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/person_page.dart';

import '../../features/example/presentation/pages/example_page.dart';
import 'app_navigator.dart';
import 'route_names.dart';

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
    switch (settings.name) {
      case RouteNames.example:
        return _pageRoute(settings, const ExamplePage());
      default:
        return _pageRoute(settings, const ExamplePage());
    }
  }

  static PageRoute<T> _pageRoute<T>(RouteSettings settings, Widget page) {
    return AppPageRoute<T>(builder: (_) => page, settings: settings);
  }
}
