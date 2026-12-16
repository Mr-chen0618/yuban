import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';
import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_ios_youbanliao2/app/data/mock/community_mock_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;
  late DiskCommunityRepository repository;
  final seed = File('assets/community/seed.json').readAsString;
  const phone = '18800000000';

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('youbanliao-test-');
    file = File('${directory.path}/data/state.json');
    repository = DiskCommunityRepository(file, seed);
  });

  tearDown(() async => directory.delete(recursive: true));

  test('四位验证码绑定手机号，成功登录后不能重复使用', () async {
    await expectLater(
      repository.verifyLoginCode(phone, '8888'),
      throwsFormatException,
    );
    await repository.requestLoginCode(phone);
    await expectLater(
      repository.verifyLoginCode('13900139000', '8888'),
      throwsFormatException,
    );
    await expectLater(
      repository.verifyLoginCode(phone, '1234'),
      throwsFormatException,
    );
    expect((await repository.read()).currentId, isNull);

    final signed = await repository.verifyLoginCode(phone, '8888');
    expect(signed.me?.name, '迟遇');
    await repository.signOut();
    await expectLater(
      repository.verifyLoginCode(phone, '8888'),
      throwsFormatException,
    );
  });

  test('验证码在会话写入失败后仍可用于重试', () async {
    await repository.read();
    await repository.requestLoginCode(phone);
    final unavailable = await Directory('${file.path}.tmp').create();
    await expectLater(
      repository.verifyLoginCode(phone, '8888'),
      throwsA(isA<FileSystemException>()),
    );
    await unavailable.delete();
    final signed = await repository.verifyLoginCode(phone, '8888');
    expect(signed.me?.name, '迟遇');
  });

  test('旧审核账号只补充一次活动和动态，保留资料和聊天', () async {
    const oldId = 'local-13800138000';
    const activity = 'review-photo-walk';
    const post = 'review-coffee-notes';
    final old =
        jsonDecode((await seed()).replaceAll('local-18800000000', oldId))
            as Json;
    old['version'] = 1;
    (old['entries'] as List).removeWhere(
      (row) => row['id'].startsWith('review-'),
    );
    (old['links'] as List).removeWhere(
      (row) => row['target'].startsWith('review-'),
    );
    (old['comments'] as List).removeWhere(
      (row) => row['id'].startsWith('review-'),
    );
    (old['profiles'] as List).singleWhere((row) => row['id'] == oldId)['name'] =
        '已修改的昵称';
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(old));

    await repository.requestLoginCode(phone);
    final signed = await repository.verifyLoginCode(phone, '8888');
    expect(signed.currentId, oldId);
    expect(signed.me?.name, '已修改的昵称');
    expect(signed.entry('my-court')?.owner, oldId);
    expect(signed.latestConversations['breeze'], isNotNull);
    expect(signed.entry(activity)?.owner, oldId);
    expect(signed.entry(post)?.owner, oldId);
    expect(signed.count(Reaction.join, activity), 1);
    expect(signed.comments.where((row) => row.target == post), hasLength(1));

    await repository.deleteEntry(post);
    final reopened = await DiskCommunityRepository(file, seed).read();
    expect(reopened.entry(post), isNull);
    expect(reopened.entries.where((row) => row.id == activity), hasLength(1));
  });

  test('升级旧审核私信时移除旧示例并保留用户消息', () async {
    final old = jsonDecode(await seed()) as Json;
    old['version'] = 2;
    final messages = old['messages'] as List;
    messages.first['date'] = '';
    messages.addAll([
      {
        'id': 'm4',
        'author': 'mint',
        'target': 'local-18800000000',
        'text': '周五有网球局，报名不？',
      },
      {
        'id': 'user-message',
        'author': 'local-18800000000',
        'target': 'mint',
        'text': '用户后来发的消息',
      },
    ]);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(old));

    final state = await repository.read();
    expect(state.messages.any((message) => message.id == 'm4'), isFalse);
    expect(state.messages.first.date, isNotEmpty);
    expect(state.messages.last.text, '用户后来发的消息');
    expect(jsonDecode(await file.readAsString())['version'], 3);
  });

  test('首次初始化、重启保留和显式重置', () async {
    expect((await repository.read()).currentId, isNull);
    expect(await file.exists(), isTrue);
    final signed = await repository.signIn(phone);
    await repository.saveProfile(signed.me!.copyWith(name: '新昵称'));
    final fresh = DiskCommunityRepository(file, seed);
    expect((await fresh.read()).me!.name, '新昵称');
    expect((await fresh.reset()).currentId, isNull);
    expect((await repository.signIn(phone)).me!.name, '迟遇');
  });

  test('删除当前本地身份及双向关联，保留其他账号和种子内容', () async {
    const localPhone = '13900139000';
    const post = 'local-post';
    const activity = 'local-activity';
    final local = await repository.signIn(localPhone);
    final account = local.currentId!;
    final media = File('${file.parent.path}/media/local.jpg');
    await media.create(recursive: true);
    await repository.saveProfile(
      local.me!.copyWith(name: '将删除的账号', photo: media.path),
    );
    await repository.saveEntry(
      Entry(
        id: post,
        owner: account,
        kind: EntryKind.post,
        title: '动态',
        body: '本地发布',
        images: [media.path],
      ),
    );
    await repository.saveEntry(
      Entry(
        id: activity,
        owner: account,
        kind: EntryKind.activity,
        title: '活动',
        body: '本地活动',
      ),
    );
    final existing = (await repository.signIn(phone)).currentId!;
    await repository.comment(post, '互动');
    await repository.setReaction(Reaction.like, post, true);
    await repository.recordProfileVisit(account);
    await repository.sendMessage(account, '消息');
    await repository.submit('report:$post', '需处理');
    await repository.sendMessage('breeze', '保留');
    await repository.signIn(localPhone);
    await repository.markConversationRead(existing);
    await repository.invite(activity, existing);
    await expectLater(
      repository.deleteLocalAccount(existing),
      throwsFormatException,
    );
    await repository.deleteLocalAccount(account);

    final fresh = DiskCommunityRepository(file, seed);
    final saved = await fresh.read();
    expect(saved.currentId, isNull);
    expect(saved.profile(account), isNull);
    expect(saved.profile(existing), isNotNull);
    expect(saved.entry(post), isNull);
    expect(saved.entry(activity), isNull);
    expect(saved.entry('post-exhibit'), isNotNull);
    expect(saved.comments.where((record) => record.target == post), isEmpty);
    expect(saved.links.where((record) => record.target == post), isEmpty);
    expect(
      saved.invitations.where((record) => record.entry == activity),
      isEmpty,
    );
    expect(saved.messages.where((record) => record.target == account), isEmpty);
    expect(saved.messages.any((record) => record.text == '保留'), isTrue);
    expect(
      saved.submissions.where(
        (record) =>
            record.author == account ||
            record.target == 'profile_visit:$account' ||
            record.target == 'report:$post',
      ),
      isEmpty,
    );
    expect(await media.exists(), isFalse);
    expect((await fresh.signIn(localPhone)).me!.name, isEmpty);
  });

  test('活动报名、动态增删改查、评论、点赞、收藏和举报真实写盘', () async {
    final signed = await repository.signIn(phone);
    final actor = signed.currentId!;
    await repository.saveEntry(
      Entry(
        id: 'new-post',
        owner: actor,
        kind: EntryKind.post,
        title: '发布',
        body: '看展之后',
      ),
    );
    await repository.saveEntry(
      Entry(
        id: 'new-post',
        owner: actor,
        kind: EntryKind.post,
        title: '编辑',
        body: '下次带相机',
      ),
    );
    await repository.setReaction(Reaction.join, 'hike', true);
    await repository.setReaction(Reaction.like, 'new-post', true);
    await repository.setReaction(Reaction.save, 'new-post', true);
    await repository.comment('new-post', '下次一起');
    await repository.submit('report:post-exhibit', '举报内容');
    final reopened = await DiskCommunityRepository(file, seed).read();
    expect(reopened.entry('new-post')?.title, '编辑');
    expect(reopened.count(Reaction.join, 'hike'), 6);
    expect(reopened.has(Reaction.like, 'new-post'), isTrue);
    expect(reopened.has(Reaction.save, 'new-post'), isTrue);
    expect(reopened.comments.last.text, '下次一起');
    expect(reopened.submissions.last.target, 'report:post-exhibit');
    await repository.deleteEntry('new-post');
    await repository.setReaction(Reaction.join, 'hike', false);
    final updated = await repository.read();
    expect(updated.entry('new-post'), isNull);
    expect(
      updated.comments.where((comment) => comment.target == 'new-post'),
      isEmpty,
    );
    expect(updated.count(Reaction.like, 'new-post'), 0);
    expect(updated.count(Reaction.save, 'new-post'), 0);
    expect(updated.count(Reaction.join, 'hike'), 5);
  });

  test('重复和并发写入按文件串行化，失败后一条可继续写', () async {
    await repository.signIn(phone);
    final another = DiskCommunityRepository(file, seed);
    await Future.wait([
      for (var n = 0; n < 24; n++)
        (n.isEven ? repository : another).comment('post-exhibit', 'comment $n'),
      repository.setReaction(Reaction.join, 'hike', true),
      another.setReaction(Reaction.join, 'hike', true),
    ]);
    await expectLater(
      another.comment('post-exhibit', ' '),
      throwsFormatException,
    );
    await repository.comment('post-exhibit', '可继续写入');
    final state = await another.read();
    expect(state.count(Reaction.join, 'hike'), 6);
    expect(
      state.comments.where((row) => row.target == 'post-exhibit'),
      hasLength(27),
    );
    expect(state.comments.last.text, '可继续写入');
  });

  test('损坏 JSON 和未知枚举保持原文件并可显式恢复', () async {
    await repository.read();
    await file.writeAsString('{bad');
    await expectLater(repository.read(), throwsFormatException);
    expect(await file.readAsString(), '{bad');
    final invalid = jsonDecode(await seed()) as Json;
    invalid['links'][0]['kind'] = 'unknown';
    await file.writeAsString(jsonEncode(invalid));
    await expectLater(repository.signIn(phone), throwsFormatException);
    expect(
      jsonDecode(await file.readAsString())['links'][0]['kind'],
      'unknown',
    );
    expect((await repository.reset()).entries, isNotEmpty);
  });

  test('邀请联动参与列表，拉黑影响消息与邀请，解除恢复', () async {
    await repository.signIn(phone);
    await repository.respond('i1', InvitationStatus.accepted);
    expect((await repository.read()).has(Reaction.join, 'exhibit'), isTrue);
    await repository.invite('my-court', 'moon');
    await expectLater(
      repository.invite('my-court', 'moon'),
      throwsFormatException,
    );
    await repository.setReaction(Reaction.block, 'moon', true);
    await expectLater(
      repository.sendMessage('moon', '你好'),
      throwsFormatException,
    );
    await expectLater(
      repository.invite('my-court', 'moon'),
      throwsFormatException,
    );
    await repository.setReaction(Reaction.block, 'moon', false);
    await repository.sendMessage('moon', '你好');
    final state = await DiskCommunityRepository(file, seed).read();
    expect(state.messages.last.text, '你好');
    expect(state.invitations.first.status, InvitationStatus.accepted);
    expect(state.invitations.last.recipient, 'moon');
  });

  test('单向拉黑对双方隐藏动态、会话和未读，解除后恢复', () async {
    final account = (await repository.signIn(phone)).currentId!;
    const otherPhone = '13900139000';
    final other = (await repository.signIn(otherPhone)).currentId!;
    await repository.sendMessage(account, '新消息');
    await repository.saveEntry(
      Entry(
        id: 'other-post',
        owner: other,
        kind: EntryKind.post,
        title: '另一位用户的动态',
        body: '这是一条公开动态。',
      ),
    );

    final before = await repository.signIn(phone);
    expect(before.canSee(before.entry('other-post')!), isTrue);
    expect(before.latestConversations, contains(other));
    expect(before.unreadFrom(other), 1);
    await repository.sendMessage(other, '回复');

    final blocked = await repository.setReaction(Reaction.block, other, true);
    expect(blocked.canSee(blocked.entry('other-post')!), isFalse);
    expect(blocked.latestConversations, isNot(contains(other)));
    expect(blocked.unreadFrom(other), 0);

    final reverse = await repository.signIn(otherPhone);
    expect(reverse.has(Reaction.block, account), isFalse);
    expect(reverse.isBlockedWith(account), isTrue);
    expect(reverse.canSee(reverse.entry('review-coffee-notes')!), isFalse);
    expect(reverse.latestConversations, isNot(contains(account)));
    expect(reverse.unreadFrom(account), 0);
    await expectLater(
      repository.comment('review-coffee-notes', '无法发送给对方'),
      throwsFormatException,
    );

    await repository.signIn(phone);
    await repository.setReaction(Reaction.block, other, false);
    final restored = await repository.signIn(otherPhone);
    expect(restored.canSee(restored.entry('review-coffee-notes')!), isTrue);
    expect(restored.latestConversations, contains(account));
    expect(restored.unreadFrom(account), 1);
  });

  test('限制私有内容、他人编辑与报名截止和名额', () async {
    await repository.signIn(phone);
    await expectLater(repository.deleteEntry('court'), throwsFormatException);
    final me = (await repository.read()).me!;
    await repository.saveEntry(
      Entry(
        id: 'private',
        owner: me.id,
        kind: EntryKind.post,
        title: '只给自己',
        body: '仅本人可见',
        private: true,
      ),
    );
    await repository.saveEntry(
      Entry(
        id: 'past',
        owner: me.id,
        kind: EntryKind.activity,
        title: '已经截止',
        body: '超过报名时间',
        deadline: '2000-01-01',
      ),
    );
    await repository.signIn('13900139000');
    await expectLater(
      repository.comment('private', '看不到'),
      throwsFormatException,
    );
    await expectLater(
      repository.setReaction(Reaction.join, 'past', true),
      throwsFormatException,
    );
    await repository.setReaction(Reaction.join, 'exhibit', true);
    await repository.signIn(phone);
    await expectLater(
      repository.respond('i1', InvitationStatus.accepted),
      throwsFormatException,
    );
    expect(
      (await repository.read()).invitations.first.status,
      InvitationStatus.pending,
    );
  });

  test('取消报名同步清退邀请并允许发起人重新邀请', () async {
    await repository.signIn(phone);
    const peer = '13900139000';
    final other = await repository.signIn(peer);
    await repository.signIn(phone);
    await repository.invite('my-court', other.currentId!);
    final invitation = (await repository.read()).invitations.last;
    await repository.signIn(peer);
    await repository.respond(invitation.id, InvitationStatus.accepted);
    final withdrawn = await repository.setReaction(
      Reaction.join,
      invitation.entry,
      false,
    );
    expect(withdrawn.has(Reaction.join, invitation.entry), isFalse);
    expect(withdrawn.invitations.last.status, InvitationStatus.withdrawn);
    await repository.signIn(phone);
    expect(
      (await repository.invite(
        'my-court',
        other.currentId!,
      )).invitations.last.status,
      InvitationStatus.pending,
    );
  });

  test('旧会话收到最新一条消息后置顶', () async {
    final snapshot = await repository.signIn(phone);
    expect(snapshot.latestConversations.keys, ['sunny', 'breeze']);
    await repository.sendMessage('breeze', '明天见');
    final reopened = await DiskCommunityRepository(file, seed).read();
    expect(reopened.latestConversations.keys.first, 'breeze');
    expect(reopened.latestConversations['breeze']?.text, '明天见');
  });

  test('并发更新不同设置字段均落盘', () async {
    await repository.signIn(phone);
    await Future.wait([
      repository.updatePreferences(online: false),
      repository.updatePreferences(reminders: false),
    ]);
    final profile = (await DiskCommunityRepository(file, seed).read()).me!;
    expect(profile.online, isFalse);
    expect(profile.reminders, isFalse);
  });

  test('删除未引用的相册副本，保持共享副本直到最后引用被删除，重置清空媒体', () async {
    final actor = (await repository.signIn(phone)).currentId!;
    final media = await Directory('${file.parent.path}/media').create();
    final shared = await File(
      '${media.path}/shared.jpg',
    ).writeAsString('shared');
    final unused = await File(
      '${media.path}/unused.jpg',
    ).writeAsString('unused');
    await repository.saveEntry(
      Entry(
        id: 'post-1',
        owner: actor,
        kind: EntryKind.post,
        title: '带图动态',
        body: '示例',
        images: [shared.path, unused.path],
      ),
    );
    await repository.saveEntry(
      Entry(
        id: 'post-2',
        owner: actor,
        kind: EntryKind.post,
        title: '带图动态',
        body: '示例',
        images: [shared.path],
      ),
    );
    await repository.deleteEntry('post-1');
    expect(await shared.exists(), isTrue);
    expect(await unused.exists(), isFalse);
    await repository.reset();
    expect(await media.exists(), isFalse);
  });

  test('媒体清理遇权限错误时发布已提交状态，恢复后自动重试', () async {
    final actor = (await repository.signIn(phone)).currentId!;
    final media = await Directory('${file.parent.path}/media').create();
    final photo = await File(
      '${media.path}/locked.jpg',
    ).writeAsString('cached');
    await repository.saveEntry(
      Entry(
        id: 'locked',
        owner: actor,
        kind: EntryKind.post,
        title: '带图动态',
        body: '示例',
        images: [photo.path],
      ),
    );
    final lock = await Process.run('chmod', ['0555', media.path]);
    expect(lock.exitCode, 0);
    try {
      final updated = await repository.deleteEntry('locked');
      expect(updated.entry('locked'), isNull);
      expect(updated.pendingMediaDeletes, [photo.path]);
      expect(await photo.exists(), isTrue);
      expect((await repository.read()).entry('locked'), isNull);
    } finally {
      final unlock = await Process.run('chmod', ['0755', media.path]);
      expect(unlock.exitCode, 0);
    }
    final reopened = await DiskCommunityRepository(file, seed).read();
    expect(reopened.entry('locked'), isNull);
    expect(reopened.pendingMediaDeletes, isEmpty);
    expect(await photo.exists(), isFalse);
  }, skip: !Platform.isMacOS);
}
