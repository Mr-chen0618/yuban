import 'dart:convert';
import 'dart:io';

import 'package:flutter_ios_youbanliao2/app/data/model/community_state_model.dart';
import 'package:flutter_ios_youbanliao2/app/data/repository/community_repository.dart';
import 'package:flutter_ios_youbanliao2/core/storage/atomic_json_file.dart';
import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';
import 'package:flutter_ios_youbanliao2/core/utils/input_validator.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/model/invitation_model.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/model/contact_model.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/model/link_model.dart';
import 'package:flutter_ios_youbanliao2/features/support/data/request-model/support_request_model.dart';
import 'package:uuid/uuid.dart';

import 'community_transaction_draft.dart';
import 'review_account_seed.dart';

/// 串行提交跨业务磁盘快照和媒体清理记录。
class DiskCommunityRepository implements CommunityRepository {
  DiskCommunityRepository(
    this.file,
    this.loadSeed, {
    this.authDelay = Duration.zero,
  });

  static const _loginCode = '8888';

  ({String phone, DateTime expiresAt})? _loginChallenge;

  /// 模拟验证码与登录请求的往返耗时。
  final Duration authDelay;
  final File file;
  final Future<String> Function() loadSeed;
  late final AtomicJsonFile _storage = AtomicJsonFile(file);

  ({CommunityState state, int version}) _decode(String data) {
    try {
      final json = jsonDecode(data) as Json;
      const collections = [
        'profiles',
        'entries',
        'links',
        'comments',
        'messages',
        'submissions',
        'invitations',
      ];
      final version = json['version'];
      if (version is! int ||
          (version < 1 || version > CommunityState.jsonVersion) ||
          collections.any((key) => json[key] is! List)) {
        throw const FormatException();
      }
      final state = CommunityState.fromJson(json);
      if (state.currentId != null && state.me == null) {
        throw const FormatException();
      }
      return (state: state, version: version);
    } on Object {
      throw const FormatException('本地数据无法读取，原文件已保留。');
    }
  }

  Future<CommunityState> _seed() async {
    final seed = _decode(await loadSeed()).state;
    await _storage.write(seed.toJson());
    return seed;
  }

  Future<CommunityState> _read() async {
    if (!await file.exists()) return _seed();
    final stored = _decode(await file.readAsString());
    var state = stored.state;
    // 只补齐旧版示例用户缺失的公开展示字段，不覆盖姓名、头像等已有资料。
    final legacy = state.profiles.where(
      (profile) =>
          const {'breeze', 'moon', 'poetry'}.contains(profile.id) &&
          (profile.showcase == null || profile.showcase!.nearbyGallery.isEmpty),
    );
    final upgradeReviewSeed =
        stored.version == 1 && ReviewAccountSeed.canUpgrade(state);
    final upgradeReviewMessages =
        stored.version < 3 && ReviewAccountSeed.canUpgrade(state);
    if (legacy.isNotEmpty || upgradeReviewSeed || upgradeReviewMessages) {
      final seed = _decode(await loadSeed()).state;
      final draft = CommunityTransactionDraft(state);
      for (final profile in legacy) {
        final source = seed.profile(profile.id)?.showcase;
        if (source == null) continue;
        final index = draft.profiles.indexWhere(
          (item) => item.id == profile.id,
        );
        draft.profiles[index] = profile.copyWith(showcase: source);
      }
      if (upgradeReviewSeed) {
        ReviewAccountSeed.upgrade(state, seed, draft);
      }
      if (upgradeReviewMessages) {
        ReviewAccountSeed.upgradeMessages(state, seed, draft);
      }
      state = draft.snapshot();
      // 记下本次种子升级，用户后续删除记录时不会再次补回。
      await _storage.write(state.toJson());
    }
    return _retryMediaCleanup(state);
  }

  Future<CommunityState> _change(
    void Function(CommunityState, CommunityTransactionDraft) edit, {
    void Function()? onCommitted,
  }) => _storage.run(() async {
    final state = await _read();
    final draft = CommunityTransactionDraft(state);
    edit(state, draft);
    final next = draft.snapshot();
    final retained = _mediaReferences(next);
    final removed = _mediaReferences(state).difference(retained);
    final pending = {
      ...state.pendingMediaDeletes,
      ...removed,
    }.difference(retained);
    final withCleanup = next.copyWith(pendingMediaDeletes: pending.toList());
    await _storage.write(withCleanup.toJson());
    onCommitted?.call();
    return _retryMediaCleanup(withCleanup);
  });

  Directory get _media => Directory('${file.parent.absolute.path}/media');

  bool _isMediaPath(String path) =>
      path.startsWith('/') && File(path).parent.absolute.path == _media.path;

  Set<String> _mediaReferences(CommunityState state) => {
    for (final profile in state.profiles) profile.photo,
    for (final entry in state.entries) ...entry.images,
  }.where(_isMediaPath).toSet();

  /// JSON 是业务提交边界，清理失败时保留队列供下次读取重试。
  Future<CommunityState> _retryMediaCleanup(CommunityState state) async {
    if (state.pendingMediaDeletes.isEmpty) return state;
    final retained = _mediaReferences(state);
    final remaining = <String>[];
    for (final path in state.pendingMediaDeletes) {
      if (!_isMediaPath(path) || retained.contains(path)) continue;
      try {
        await File(path).delete();
      } on FileSystemException catch (error) {
        // 已被清理的文件可安全跳过，其他错误留待重试。
        if (error.osError?.errorCode != 2) remaining.add(path);
      }
    }
    if (remaining.isEmpty) {
      try {
        if (await _media.exists() && await _media.list().isEmpty) {
          await _media.delete();
        }
      } on FileSystemException {
        // 空目录清理不影响媒体删除结果。
      }
    }
    final cleaned = state.copyWith(pendingMediaDeletes: remaining);
    try {
      await _storage.write(cleaned.toJson());
      return cleaned;
    } on FileSystemException {
      return state;
    }
  }

  /// 加载持久化快照并按需重试照片清理。
  @override
  Future<CommunityState> read() => _storage.run(_read);

  /// 恢复初始数据并登记待清理照片。
  @override
  Future<CommunityState> reset() => _storage.run(() async {
    final seed = _decode(await loadSeed()).state;
    final files = await _media.exists()
        ? await _media
              .list(followLinks: false)
              .where((item) => item is File)
              .map((item) => item.path)
              .toList()
        : <String>[];
    final reset = seed.copyWith(pendingMediaDeletes: files);
    await _storage.write(reset.toJson());
    return _retryMediaCleanup(reset);
  });

  String _actor(CommunityState state) =>
      state.currentId ?? (throw const FormatException('请先登录'));

  String _text(String value, int max) {
    final text = value.trim();
    if (!InputValidator.isVerifyNotEmpty(text) || text.runes.length > max) {
      throw FormatException('请输入 1 到 $max 个字符');
    }
    return text;
  }

  void _requirePeer(CommunityState state, String id) {
    if (state.profile(id) == null ||
        _actor(state) == id ||
        state.isBlockedWith(id)) {
      throw const FormatException('该用户当前不可联系');
    }
  }

  void _requireEntry(CommunityState state, String id) {
    final entry = state.entry(id);
    if (entry == null || !state.canSee(entry)) {
      throw const FormatException('内容已不可见');
    }
  }

  /// 为手机号建立有效期为五分钟的登录挑战。
  @override
  Future<void> requestLoginCode(String phone) async {
    if (!InputValidator.isPhoneNumber(phone)) {
      throw const FormatException('请输入有效的手机号');
    }
    if (authDelay > Duration.zero) await Future<void>.delayed(authDelay);
    _loginChallenge = (
      phone: phone,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
  }

  /// 校验当前挑战并写入登录会话。
  @override
  Future<CommunityState> verifyLoginCode(String phone, String code) async {
    if (authDelay > Duration.zero) await Future<void>.delayed(authDelay);
    ({String phone, DateTime expiresAt})? accepted;
    return _change(
      (state, draft) {
        final challenge = _loginChallenge;
        if (challenge == null || challenge.phone != phone) {
          throw const FormatException('请先获取验证码');
        }
        if (!DateTime.now().isBefore(challenge.expiresAt)) {
          throw const FormatException('验证码已过期，请重新获取');
        }
        if (code != _loginCode) {
          throw const FormatException('验证码错误');
        }
        accepted = challenge;
        _setSignedInProfile(state, draft, phone);
      },
      onCommitted: () {
        // 会话写入成功才消费验证码，且不覆盖期间为新请求建立的挑战。
        if (identical(_loginChallenge, accepted)) _loginChallenge = null;
      },
    );
  }

  /// 为仓库测试直接建立本地会话。
  Future<CommunityState> signIn(String phone) =>
      _change((state, draft) => _setSignedInProfile(state, draft, phone));

  /// 使用手机号找到或建立本地身份。
  void _setSignedInProfile(
    CommunityState state,
    CommunityTransactionDraft draft,
    String phone,
  ) {
    if (!InputValidator.isPhoneNumber(phone)) {
      throw const FormatException('请输入有效的手机号');
    }
    // 旧安装继续使用原账号 ID，以保留已有活动、联系人和消息。
    final id = phone == ReviewAccountSeed.phone
        ? ReviewAccountSeed.profileIdFor(state)
        : 'local-$phone';
    if (state.profile(id) == null) {
      draft.profiles.add(Profile(id: id, name: ''));
    }
    draft.currentId = id;
  }

  /// 清除当前会话并保留业务记录。
  @override
  Future<CommunityState> signOut() =>
      _change((_, draft) => draft.currentId = null);

  /// 一次提交删除身份和业务关系，孤立媒体交由持久化队列清理。
  @override
  Future<CommunityState> deleteLocalAccount(String profileId) {
    final challenge = _loginChallenge;
    return _change(
      (state, draft) {
        final actor = _actor(state);
        if (actor != profileId) throw const FormatException('登录账号已变更');

        final entryIds = {
          for (final entry in state.entries)
            if (entry.owner == actor) entry.id,
        };
        final relatedTopics = {
          'profile_visit:$actor',
          'conversation_read:$actor',
          'report:$actor',
          for (final id in entryIds) 'report:$id',
        };
        draft.currentId = null;
        draft.profiles.removeWhere((record) => record.id == actor);
        draft.entries.removeWhere((record) => entryIds.contains(record.id));
        draft.links.removeWhere(
          (record) =>
              record.actor == actor ||
              record.target == actor ||
              entryIds.contains(record.target),
        );
        draft.comments.removeWhere(
          (record) =>
              record.author == actor || entryIds.contains(record.target),
        );
        draft.messages.removeWhere(
          (record) => record.author == actor || record.target == actor,
        );
        draft.submissions.removeWhere(
          (record) =>
              record.author == actor || relatedTopics.contains(record.target),
        );
        draft.invitations.removeWhere(
          (record) =>
              record.sender == actor ||
              record.recipient == actor ||
              entryIds.contains(record.entry),
        );
      },
      onCommitted: () {
        // 忽略删除开始后新生成的登录挑战。
        if (identical(_loginChallenge, challenge)) _loginChallenge = null;
      },
    );
  }

  /// 保存当前用户可编辑的资料。
  @override
  Future<CommunityState> saveProfile(Profile profile) => _change((
    state,
    draft,
  ) {
    if (profile.id != _actor(state)) throw const FormatException('不可编辑他人资料');
    final rows = draft.profiles;
    final index = rows.indexWhere((row) => row.id == profile.id);
    rows[index] = profile.copyWith(name: _text(profile.name, 20));
  });

  @override
  Future<CommunityState> recordProfileVisit(String profileId) =>
      _change((state, draft) {
        final actor = _actor(state);
        _requirePeer(state, profileId);
        final target = 'profile_visit:$profileId';
        draft.submissions.removeWhere(
          (record) => record.author == actor && record.target == target,
        );
        _addContact(draft.submissions, actor, target, '查看资料', 20);
      });

  /// 合并用户设置，避免独立开关相互覆盖。
  @override
  Future<CommunityState> updatePreferences({bool? online, bool? reminders}) =>
      _change((state, draft) {
        final actor = _actor(state);
        final index = draft.profiles.indexWhere((row) => row.id == actor);
        draft.profiles[index] = draft.profiles[index].copyWith(
          online: online,
          reminders: reminders,
        );
      });

  /// 新增或更新本人的活动及动态。
  @override
  Future<CommunityState> saveEntry(Entry entry) => _change((state, draft) {
    final actor = _actor(state);
    final existing = state.entry(entry.id);
    if (entry.owner != actor || (existing != null && existing.owner != actor)) {
      throw const FormatException('不可编辑他人发布的内容');
    }
    final encoded = entry.copyWith(
      title: _text(entry.title, 60),
      body: _text(entry.body, 500),
    );
    final rows = draft.entries;
    final index = rows.indexWhere((row) => row.id == entry.id);
    if (index < 0) {
      rows.insert(0, encoded);
    } else {
      rows[index] = encoded;
    }
  });

  /// 删除本人内容及其互动和邀请。
  @override
  Future<CommunityState> deleteEntry(String id) => _change((state, draft) {
    if (state.entry(id)?.owner != _actor(state)) {
      throw const FormatException('只能删除自己发布的内容');
    }
    draft.entries.removeWhere((row) => row.id == id);
    draft.comments.removeWhere((row) => row.target == id);
    draft.links.removeWhere((row) => row.target == id);
    draft.invitations.removeWhere((row) => row.entry == id);
  });

  /// 同步写入关系、收藏、点赞或报名状态。
  @override
  Future<CommunityState> setReaction(
    Reaction kind,
    String target,
    bool active,
  ) => _change((state, draft) {
    final actor = _actor(state);
    final rows = draft.links;
    if (kind == Reaction.join && state.entry(target)?.completed == true) {
      throw const FormatException('活动已完成');
    }
    if (state.has(kind, target) == active) return;
    if (!active) {
      rows.removeWhere(
        (row) => row.kind == kind && row.actor == actor && row.target == target,
      );
      if (kind == Reaction.join) {
        // 同一提交内同步已接受邀请，避免报名和邀请状态分离。
        for (var index = 0; index < draft.invitations.length; index++) {
          final invitation = draft.invitations[index];
          if (invitation.entry == target &&
              invitation.recipient == actor &&
              invitation.status == InvitationStatus.accepted) {
            draft.invitations[index] = invitation.copyWith(
              status: InvitationStatus.withdrawn,
            );
          }
        }
      }
      return;
    }
    if (kind == Reaction.follow || kind == Reaction.block) {
      _requirePeer(state, target);
    } else {
      _requireEntry(state, target);
    }
    if (kind == Reaction.join) {
      final entry = state.entry(target)!;
      if (entry.kind != EntryKind.activity ||
          entry.owner == actor ||
          entry.completed) {
        throw const FormatException('不可报名此活动');
      }
      final deadline = DateTime.tryParse(entry.deadline);
      if ((deadline != null && !deadline.isAfter(DateTime.now())) ||
          (entry.capacity > 0 && state.count(kind, target) >= entry.capacity)) {
        throw const FormatException('报名已截止或名额已满');
      }
    }
    rows.add(Link(kind, actor, target));
  });

  void _addContact(
    List<Contact> records,
    String actor,
    String target,
    String text,
    int max,
  ) {
    records.add(
      Contact(
        const Uuid().v4(),
        actor,
        target,
        _text(text, max),
        date: DateTime.now().toIso8601String(),
      ),
    );
  }

  /// 给可见动态添加评论。
  @override
  Future<CommunityState> comment(String entry, String text) =>
      _change((state, draft) {
        _requireEntry(state, entry);
        if (state.entry(entry)?.kind != EntryKind.post) {
          throw const FormatException('该内容不支持评论');
        }
        _addContact(draft.comments, _actor(state), entry, text, 200);
      });

  /// 向当前允许联系的用户发送消息。
  @override
  Future<CommunityState> sendMessage(String recipient, String text) =>
      _change((state, draft) {
        _requirePeer(state, recipient);
        _addContact(draft.messages, _actor(state), recipient, text, 500);
      });

  @override
  Future<CommunityState> markConversationRead(String peer) =>
      _change((state, draft) {
        final actor = _actor(state);
        _requirePeer(state, peer);
        final latest = state.messages.reversed
            .where((record) => record.author == peer && record.target == actor)
            .firstOrNull;
        if (latest == null) return;
        final target = 'conversation_read:$peer';
        draft.submissions.removeWhere(
          (row) => row.author == actor && row.target == target,
        );
        _addContact(draft.submissions, actor, target, latest.id, 100);
      });

  /// 按原有记录格式保存咨询或反馈。
  @override
  Future<CommunityState> submitSupport(SupportRequestModel request) =>
      submit(request.topic, request.content);

  /// 保存内容治理和本地演示记录。
  @override
  Future<CommunityState> submit(String topic, String text) =>
      _change((state, draft) {
        _addContact(draft.submissions, _actor(state), topic, text, 600);
      });

  /// 发起一条关联自有活动的邀请。
  @override
  Future<CommunityState> invite(String entry, String recipient) =>
      _change((state, draft) {
        final actor = _actor(state);
        final activity = state.entry(entry);
        _requirePeer(state, recipient);
        if (activity?.owner != actor || activity?.kind != EntryKind.activity) {
          throw const FormatException('请选择自己发起的活动');
        }
        if (state.invitations.any(
          (v) =>
              v.entry == entry &&
              v.sender == actor &&
              v.recipient == recipient &&
              (v.status == InvitationStatus.pending ||
                  v.status == InvitationStatus.accepted),
        )) {
          throw const FormatException('已经邀请过该用户');
        }
        draft.invitations.add(
          Invitation(
            id: const Uuid().v4(),
            entry: entry,
            sender: actor,
            recipient: recipient,
            createdAt: DateTime.now(),
          ),
        );
      });

  /// 处理收到的邀请，并同步写入参与记录。
  @override
  Future<CommunityState> respond(String invitation, InvitationStatus status) =>
      _change((state, draft) {
        final actor = _actor(state);
        final row = draft.invitations
            .where((row) => row.id == invitation)
            .firstOrNull;
        if (row == null ||
            row.recipient != actor ||
            row.status != InvitationStatus.pending ||
            (status != InvitationStatus.accepted &&
                status != InvitationStatus.declined)) {
          throw const FormatException('这条邀请已不可处理');
        }
        final entry = state.entry(row.entry);
        _requirePeer(state, row.sender);
        if (entry == null) throw const FormatException('该活动已删除');
        if (status == InvitationStatus.accepted &&
            !state.has(Reaction.join, entry.id)) {
          if (entry.completed) throw const FormatException('活动已完成');
          final deadline = DateTime.tryParse(entry.deadline);
          if ((deadline != null && !deadline.isAfter(DateTime.now())) ||
              (entry.capacity > 0 &&
                  state.count(Reaction.join, entry.id) >= entry.capacity)) {
            throw const FormatException('报名已截止或名额已满');
          }
          draft.links.add(Link(Reaction.join, actor, entry.id));
        }
        final index = draft.invitations.indexOf(row);
        draft.invitations[index] = row.copyWith(status: status);
      });
}
