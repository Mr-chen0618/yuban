import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/app_navigator.dart';

/// 通过统一导航打开业务页面。
Future<T?> openPage<T>(BuildContext context, Widget page, {String? name}) =>
    AppNavigator.push<T>(context, page: page, name: name);
