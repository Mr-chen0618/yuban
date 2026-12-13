import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/model/invitation_model.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/model/contact_model.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/model/link_model.dart';

/// 应用业务共享的不可变快照。
class CommunityState {
  static const jsonVersion = 2;

  CommunityState({
    required this.currentId,
    required List<String> pendingMediaDeletes,
    required List<Profile> profiles,
    required List<Entry> entries,
    required List<Link> links,
    required List<Contact> comments,
    required List<Contact> messages,
    required List<Contact> submissions,
    required List<Invitation> invitations,
  }) : pendingMediaDeletes = List.unmodifiable(pendingMediaDeletes),
       profiles = List.unmodifiable(profiles),
       entries = List.unmodifiable(entries),
       links = List.unmodifiable(links),
       comments = List.unmodifiable(comments),
       messages = List.unmodifiable(messages),
       submissions = List.unmodifiable(submissions),
       invitations = List.unmodifiable(invitations);

  CommunityState.fromJson(Json json)
    : currentId = json['currentId'] as String?,
      pendingMediaDeletes = List<String>.unmodifiable(
        json['pendingMediaDeletes'] as List? ?? [],
      ),
      profiles = _decode(json, 'profiles', Profile.fromJson),
      entries = _decode(json, 'entries', Entry.fromJson),
      links = _decode(json, 'links', Link.fromJson),
      comments = _decode(json, 'comments', Contact.fromJson),
      messages = _decode(json, 'messages', Contact.fromJson),
      submissions = _decode(json, 'submissions', Contact.fromJson),
      invitations = _decode(json, 'invitations', Invitation.fromJson);

  CommunityState._withPendingMedia(CommunityState state, List<String> paths)
    : currentId = state.currentId,
      profiles = state.profiles,
      entries = state.entries,
      links = state.links,
      comments = state.comments,
      messages = state.messages,
      submissions = state.submissions,
      invitations = state.invitations,
      pendingMediaDeletes = List.unmodifiable(paths);

  /// 更新媒体补偿队列，复用未变更的业务列表。
  CommunityState copyWith({List<String>? pendingMediaDeletes}) =>
      CommunityState._withPendingMedia(
        this,
        pendingMediaDeletes ?? this.pendingMediaDeletes,
      );

  static List<T> _decode<T>(Json json, String key, T Function(Json) decode) =>
      List.unmodifiable(
        (json[key] as List? ?? const []).cast<Json>().map(decode),
      );

  final String? currentId;
  final List<String> pendingMediaDeletes;
  final List<Profile> profiles;
  final List<Entry> entries;
  final List<Link> links;
  final List<Contact> comments;
  final List<Contact> messages;
  final List<Contact> submissions;
  final List<Invitation> invitations;

  bool get mediaCleanupPending => pendingMediaDeletes.isNotEmpty;
  Profile? get me => profile(currentId);
  Profile? profile(String? id) => profiles.where((p) => p.id == id).firstOrNull;
  Entry? entry(String id) => entries.where((item) => item.id == id).firstOrNull;

  bool has(Reaction kind, String target, [String? actor]) => links.any(
    (link) =>
        link.kind == kind &&
        link.actor == (actor ?? currentId) &&
        link.target == target,
  );

  int count(Reaction kind, String target) =>
      links.where((link) => link.kind == kind && link.target == target).length;

  /// 任意一方拉黑时，隐藏双方之间的内容与交互。
  bool isBlockedWith(String peer, {String? viewer}) {
    final account = viewer ?? currentId;
    if (account == null) return false;
    return has(Reaction.block, peer, account) ||
        has(Reaction.block, account, peer);
  }

  /// 倒序筛出可见的访客，排除双方任意一方的黑名单。
  Iterable<Contact> visitorsFor(String id) => submissions.reversed.where(
    (record) =>
        record.target == 'profile_visit:$id' &&
        profile(record.author) != null &&
        !isBlockedWith(record.author, viewer: id),
  );

  /// 根据本地会话读取标记计算真实未读数。
  int unreadFrom(String peer) {
    final me = currentId;
    if (me == null || isBlockedWith(peer)) return 0;
    final marker = submissions.reversed
        .where(
          (record) =>
              record.author == me && record.target == 'conversation_read:$peer',
        )
        .firstOrNull
        ?.text;
    var count = 0;
    for (final message in messages.reversed) {
      if (message.author != peer || message.target != me) continue;
      if (message.id == marker) break;
      count++;
    }
    return count;
  }

  Map<String, Contact> get latestConversations {
    final threads = <String, Contact>{};
    for (final message in messages.reversed) {
      final peer = message.author == currentId
          ? message.target
          : message.target == currentId
          ? message.author
          : null;
      if (peer != null && !isBlockedWith(peer)) {
        threads.putIfAbsent(peer, () => message);
      }
    }
    return Map.unmodifiable(threads);
  }

  bool canSee(Entry entry) =>
      entry.owner == currentId ||
      (!entry.private && !isBlockedWith(entry.owner));

  Json toJson() => {
    'version': jsonVersion,
    'currentId': currentId,
    'pendingMediaDeletes': pendingMediaDeletes,
    'profiles': profiles.map((v) => v.toJson()).toList(),
    'entries': entries.map((v) => v.toJson()).toList(),
    'links': links.map((v) => v.toJson()).toList(),
    'comments': comments.map((v) => v.toJson()).toList(),
    'messages': messages.map((v) => v.toJson()).toList(),
    'submissions': submissions.map((v) => v.toJson()).toList(),
    'invitations': invitations.map((v) => v.toJson()).toList(),
  };
}
