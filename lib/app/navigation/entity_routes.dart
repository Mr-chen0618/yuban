import 'package:flutter/material.dart';

import 'app_navigator.dart';

/// 保留实体路由的原路径及按 ID 去重行为。
Future<void> openEntry(BuildContext context, String id) async {
  await AppNavigator.pushNamed<void>(context, 'entry/$id');
}

/// 跳转指定用户的公开资料。
Future<void> openPerson(BuildContext context, String id) async {
  await AppNavigator.pushNamed<void>(context, 'person/$id');
}

/// 打开与指定用户的会话。
Future<void> openChat(BuildContext context, String id) async {
  await AppNavigator.pushNamed<void>(context, 'chat/$id');
}
