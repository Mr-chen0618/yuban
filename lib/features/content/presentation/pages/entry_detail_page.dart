import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/login_access.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/pages/entry_editor_page.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/widgets/activity_detail_view_widget.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/widgets/post_detail_view_widget.dart';
import 'package:flutter_ios_youbanliao2/features/moderation/presentation/widgets/content_actions_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 展示活动或动态详情及相关交互。
class EntryDetail extends ConsumerStatefulWidget {
  const EntryDetail(this.id, {super.key});
  final String id;

  @override
  ConsumerState<EntryDetail> createState() => _EntryDetailState();
}

/// 持有页面局部交互状态和输入控制器。
class _EntryDetailState extends ConsumerState<EntryDetail> {
  final _comment = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  /// 提交当前操作并等待落盘。
  Future<void> _send() async {
    if (_isSending || !requireLogin(ref) || _comment.text.trim().isEmpty) {
      return;
    }
    setState(() => _isSending = true);
    final done = await perform(ref, (r) => r.comment(widget.id, _comment.text));
    if (!mounted) return;
    if (done) _comment.clear();
    setState(() => _isSending = false);
  }

  // 详情内容与底部操作。
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value;
    final entry = state?.entry(widget.id);
    if (state == null || entry == null || !state.canSee(entry)) {
      return const CommunityPage(title: '详情', child: Empty('该内容已不可见'));
    }
    final activity = entry.kind == EntryKind.activity;
    final author = state.profile(entry.owner);
    final mine = state.currentId == entry.owner;
    final joined = state.has(Reaction.join, entry.id);
    final saved = state.has(Reaction.save, entry.id);
    final liked = state.has(Reaction.like, entry.id);
    final comments = state.comments
        .where(
          (value) =>
              value.target == entry.id && !state.isBlockedWith(value.author),
        )
        .toList();
    if (activity) {
      return ActivityDetailView(
        entry: entry,
        author: author,
        saved: saved,
        registrationLabel: mine
            ? '编辑活动'
            : entry.completed
            ? '已完成'
            : joined
            ? '取消报名'
            : '报名',
        onSave: () => performWithLogin(
          ref,
          (repo) => repo.setReaction(Reaction.save, entry.id, !saved),
        ),
        onMore: () => showMore(context, ref, entry: entry, owner: entry.owner),
        onAuthor: author == null || mine
            ? null
            : () => openPerson(context, entry.owner),
        onChat: mine
            ? null
            : () => runWithLogin(ref, () => openChat(context, entry.owner)),
        onRegister: mine
            ? () => openPage(context, EntryEditor(entry.kind, entry: entry))
            : entry.completed
            ? null
            : () => performWithLogin(
                ref,
                (repo) => repo.setReaction(Reaction.join, entry.id, !joined),
              ),
      );
    }
    final following = author != null && state.has(Reaction.follow, author.id);
    return PostDetailView(
      entry: entry,
      author: author,
      comments: comments,
      profileOf: state.profile,
      commentInput: _comment,
      liked: liked,
      likeCount: state.count(Reaction.like, entry.id),
      saved: saved,
      following: following,
      onCommentTap: state.me == null ? () => requireLogin(ref) : null,
      onMore: () => showMore(context, ref, entry: entry, owner: entry.owner),
      onLike: () => performWithLogin(
        ref,
        (repo) => repo.setReaction(Reaction.like, entry.id, !liked),
      ),
      onSave: () => performWithLogin(
        ref,
        (repo) => repo.setReaction(Reaction.save, entry.id, !saved),
      ),
      onSend: _isSending ? null : _send,
      onAuthor: mine || author == null
          ? null
          : () => openPerson(context, author.id),
      onFollow: mine || author == null
          ? null
          : () => performWithLogin(
              ref,
              (repo) =>
                  repo.setReaction(Reaction.follow, author.id, !following),
            ),
    );
  }
}
