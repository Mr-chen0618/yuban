import 'dart:convert';
import 'dart:io';

import 'package:flutter_ios_youbanliao2/app/data/mock/community_mock_repository.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('读取原版磁盘编码并保留无关记录', () async {
    final directory = await Directory.systemTemp.createTemp('ybl-old-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/state.json');
    const raw = '''
{
  "version": 1,
  "currentId": "local-13800138000",
  "profiles": [
    {
      "id": "local-13800138000",
      "name": "旧资料"
    },
    {
      "id": "author",
      "name": "作者"
    }
  ],
  "entries": [
    {
      "id": "entry",
      "owner": "author",
      "kind": "activity",
      "title": "旧活动"
    }
  ],
  "comments": [],
  "messages": [],
  "submissions": [],
  "links": [
    {
      "kind": "join",
      "actor": "local-13800138000",
      "target": "entry"
    }
  ],
  "invitations": [
    {
      "id": "invite",
      "entry": "entry",
      "sender": "author",
      "recipient": "local-13800138000",
      "status": "accepted"
    }
  ]
}
''';
    await file.writeAsString(raw);
    final repository = DiskCommunityRepository(
      file,
      () async => throw StateError('不得加载种子'),
    );
    final old = await repository.read();
    expect(await file.readAsString(), raw);
    expect(old.me?.name, '旧资料');
    expect(old.has(Reaction.join, 'entry'), isTrue);
    expect(old.invitations.single.status, InvitationStatus.accepted);
    await repository.updatePreferences(online: false);
    final refreshed = await DiskCommunityRepository(
      file,
      () async => throw StateError('不得加载种子'),
    ).read();
    expect(refreshed.me?.online, isFalse);
    expect(refreshed.invitations.single.status, InvitationStatus.accepted);
    final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(data['version'], 2);
    expect((data['entries'] as List).single['kind'], 'activity');
    expect((data['invitations'] as List).single['status'], 'accepted');
  });
}
