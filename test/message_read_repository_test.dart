import 'dart:io';

import 'package:flutter_ios_youbanliao2/app/data/mock/community_mock_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('读取标记按账号与会话保存，读取后新消息可重新增加未读数', () async {
    final directory = await Directory.systemTemp.createTemp('youbanliao-read-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/state.json');
    final seed = File('assets/community/seed.json').readAsString;
    final repo = DiskCommunityRepository(file, seed);
    final me = (await repo.signIn('18800000000')).currentId!;
    expect((await repo.read()).unreadFrom('breeze'), 2);
    await repo.markConversationRead('breeze');
    final reopened = DiskCommunityRepository(file, seed);
    expect((await reopened.read()).unreadFrom('breeze'), 0);
    expect((await reopened.read()).unreadFrom('sunny'), 1);

    final peer = (await repo.signIn('13900139000')).currentId!;
    await repo.sendMessage(me, '你收到一条新消息');
    await repo.signIn('18800000000');
    expect((await reopened.read()).unreadFrom(peer), 1);
  });
}
