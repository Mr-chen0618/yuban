import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_ios_youbanliao2/app/data/mock/community_mock_repository.dart';
import 'package:flutter_ios_youbanliao2/app/data/model/community_state_model.dart';
import 'package:flutter_ios_youbanliao2/app/data/repository/community_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// 装配应用业务 Repository。
final communityRepositoryProvider = FutureProvider<CommunityRepository>((
  ref,
) async {
  final directory = await getApplicationSupportDirectory();
  return DiskCommunityRepository(
    File('${directory.path}/community/state.json'),
    () => rootBundle.loadString('assets/community/seed.json'),
    authDelay: const Duration(milliseconds: 750),
  );
});

final communityProvider =
    AsyncNotifierProvider<CommunityController, CommunityState>(
      CommunityController.new,
    );

class CommunityController extends AsyncNotifier<CommunityState> {
  Future<void> _queue = Future.value();

  @override
  Future<CommunityState> build() async =>
      (await ref.watch(communityRepositoryProvider.future)).read();

  /// 只在 Repository 完成持久化后更新所有订阅页面。
  Future<CommunityState> run(
    Future<CommunityState> Function(CommunityRepository) action,
  ) {
    final future = _queue.then((_) async {
      final repository = await ref.read(communityRepositoryProvider.future);
      final updated = await action(repository);
      if (ref.mounted) state = AsyncData(updated);
      return updated;
    });
    _queue = future.then<void>((_) {}, onError: (Object _) {});
    return future;
  }
}
