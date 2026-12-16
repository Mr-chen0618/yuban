import 'package:flutter_ios_youbanliao2/app/data/model/community_state_model.dart';

import 'community_transaction_draft.dart';

/// 为已有安装补充本次新增的审核账号内容。
abstract final class ReviewAccountSeed {
  static const phone = '18800000000';
  static const _profileId = 'local-$phone';
  static const _legacyProfileId = 'local-13800138000';

  /// 在旧账号存在时延续原资料和关联记录。
  static String profileIdFor(CommunityState state) =>
      state.profile(_profileId) == null &&
          state.profile(_legacyProfileId) != null
      ? _legacyProfileId
      : _profileId;

  /// 只给已有应用初始数据的安装补充审核内容。
  static bool canUpgrade(CommunityState state) =>
      state.profile('breeze') != null &&
      state.profile(profileIdFor(state)) != null;

  /// 补充本次新增的活动、动态和相关互动，已有记录优先。
  static void upgrade(
    CommunityState state,
    CommunityState seed,
    CommunityTransactionDraft draft,
  ) {
    final owner = profileIdFor(state);
    final addedEntries = <String>{};
    for (final id in ['review-photo-walk', 'review-coffee-notes']) {
      final entry = seed.entry(id);
      if (entry == null || state.entry(id) != null) continue;
      draft.entries.add(entry.copyWith(owner: owner));
      addedEntries.add(id);
    }
    draft.links.addAll(
      seed.links.where(
        (link) =>
            addedEntries.contains(link.target) &&
            state.profile(link.actor) != null &&
            !state.has(link.kind, link.target, link.actor),
      ),
    );
    final commentIds = state.comments.map((comment) => comment.id).toSet();
    draft.comments.addAll(
      seed.comments.where(
        (comment) =>
            addedEntries.contains(comment.target) &&
            state.profile(comment.author) != null &&
            !commentIds.contains(comment.id),
      ),
    );
  }

  /// 缩减旧版内置私信并补时间，用户后来发送的消息继续保留。
  static void upgradeMessages(
    CommunityState state,
    CommunityState seed,
    CommunityTransactionDraft draft,
  ) {
    final owner = profileIdFor(state);
    const removedSenders = {'m4': 'mint', 'm6': 'designer'};
    final seedById = {for (final message in seed.messages) message.id: message};
    draft.messages.removeWhere(
      (message) =>
          message.target == owner &&
          removedSenders[message.id] == message.author,
    );
    for (final (index, message) in draft.messages.indexed) {
      final original = seedById[message.id];
      if (original == null ||
          message.date.isNotEmpty ||
          message.text != original.text) {
        continue;
      }
      final author = original.author == _profileId ? owner : original.author;
      final target = original.target == _profileId ? owner : original.target;
      if (message.author == author && message.target == target) {
        draft.messages[index] = message.copyWith(date: original.date);
      }
    }
  }
}
