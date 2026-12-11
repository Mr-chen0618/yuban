import 'package:flutter_ios_youbanliao2/features/activity/data/model/invitation_model.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/model/contact_model.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/model/link_model.dart';

import '../model/community_state_model.dart';

/// 仅在一次磁盘事务中可变，提交前转换为不可变快照。
class CommunityTransactionDraft {
  CommunityTransactionDraft(CommunityState state)
    : currentId = state.currentId,
      pendingMediaDeletes = state.pendingMediaDeletes,
      profiles = List.of(state.profiles),
      entries = List.of(state.entries),
      links = List.of(state.links),
      comments = List.of(state.comments),
      messages = List.of(state.messages),
      submissions = List.of(state.submissions),
      invitations = List.of(state.invitations);

  String? currentId;
  final List<String> pendingMediaDeletes;
  final List<Profile> profiles;
  final List<Entry> entries;
  final List<Link> links;
  final List<Contact> comments;
  final List<Contact> messages;
  final List<Contact> submissions;
  final List<Invitation> invitations;

  /// 固定容器内容，使展示层只接收不可变列表。
  CommunityState snapshot() => CommunityState(
    currentId: currentId,
    pendingMediaDeletes: pendingMediaDeletes,
    profiles: profiles,
    entries: entries,
    links: links,
    comments: comments,
    messages: messages,
    submissions: submissions,
    invitations: invitations,
  );
}
