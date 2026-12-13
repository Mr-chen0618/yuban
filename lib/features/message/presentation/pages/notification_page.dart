import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 展示互动通知或系统通知。
class NotificationPage extends ConsumerWidget {
  const NotificationPage({this.interactive = false, super.key});
  final bool interactive;

  // 通知记录和空状态。
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityProvider).value!;
    final myId = state.currentId;
    final activityUpdates = state.invitations.where(
      (item) =>
          item.sender == myId &&
          item.status != InvitationStatus.pending &&
          !state.isBlockedWith(item.recipient) &&
          state.entry(item.entry) != null &&
          state.me?.reminders == true,
    );
    final replies = state.comments.where(
      (item) =>
          item.author != myId &&
          !state.isBlockedWith(item.author) &&
          state.entry(item.target)?.owner == myId,
    );
    final reactions = state.links.where(
      (item) =>
          item.actor != myId &&
          !state.isBlockedWith(item.actor) &&
          ((item.kind == Reaction.like &&
                  state.entry(item.target)?.owner == myId) ||
              (item.kind == Reaction.follow && item.target == myId)),
    );
    final tiles = <Widget>[
      if (interactive) ...[
        for (final item in replies.toList().reversed)
          ListTile(
            title: Text('${state.profile(item.author)?.name ?? '用户'} 评论了你的动态'),
            subtitle: Text(item.text),
            onTap: () => openEntry(context, item.target),
          ),
        for (final item in reactions.toList().reversed)
          ListTile(
            title: Text(
              '${state.profile(item.actor)?.name ?? '用户'} ${item.kind == Reaction.like ? '喜欢了你的动态' : '关注了你'}',
            ),
            onTap: item.kind == Reaction.like
                ? () => openEntry(context, item.target)
                : null,
          ),
      ] else ...[
        for (final item in activityUpdates.toList().reversed)
          ListTile(
            title: Text(
              '${state.profile(item.recipient)?.name ?? '用户'} ${_responseLabel(item.status)}',
            ),
            subtitle: Text(state.entry(item.entry)!.title),
            onTap: () => openEntry(context, item.entry),
          ),
      ],
    ];
    return CommunityPage(
      title: interactive ? '互动通知' : '系统通知',
      useTranslucentHeader: true,
      child: tiles.isEmpty
          ? const Align(
              alignment: Alignment(0, -.14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 128,
                    height: 128,
                    child: Stack(
                      children: [
                        Positioned(
                          width: 243.584,
                          height: 195.187,
                          left: -53.235,
                          top: -18.189,
                          child: Art('notification_empty_illustration.png'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('暂无系统消息', style: TextStyle(fontSize: 13)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(children: tiles),
                ),
              ],
            ),
    );
  }
}

String _responseLabel(InvitationStatus status) => switch (status) {
  InvitationStatus.accepted => '接受了邀请',
  InvitationStatus.declined => '婉拒了邀请',
  InvitationStatus.withdrawn => '取消了报名',
  InvitationStatus.pending => '尚未回应',
};
