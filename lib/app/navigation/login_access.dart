import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/data/model/community_state_model.dart';
import 'package:flutter_ios_youbanliao2/app/data/repository/community_repository.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 在当前浏览页上打开登录，返回后保留页面状态。
Future<bool?> openLogin(BuildContext context) {
  FocusManager.instance.primaryFocus?.unfocus();
  return openPage<bool>(context, const LoginPage());
}

/// 游客尝试账号操作时进入登录，原操作留待用户重新发起。
bool requireLogin(WidgetRef ref) {
  if (ref.read(communityProvider).value?.me != null) return true;
  openLogin(ref.context);
  return false;
}

/// 在会话校验通过后执行当前操作。
void runWithLogin(WidgetRef ref, VoidCallback action) {
  if (requireLogin(ref)) action();
}

/// 账号操作在通过会话校验后复用统一的提交反馈。
Future<bool> performWithLogin(
  WidgetRef ref,
  Future<CommunityState> Function(CommunityRepository) action,
) async => requireLogin(ref) && await perform(ref, action);
