import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/data/model/community_state_model.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/model/invitation_model.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/widgets/invitation_summary_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 展示收发活动邀请及回应操作。
class InvitationPage extends ConsumerStatefulWidget {
  const InvitationPage({
    super.key,
    this.initialTab = 0,
    this.focusInvitationId,
  });

  final int initialTab;
  final String? focusInvitationId;
  @override
  ConsumerState<InvitationPage> createState() => _InvitationPageState();
}

/// 记录收到或发出的邀请筛选项。
class _InvitationPageState extends ConsumerState<InvitationPage> {
  late int _selected = widget.initialTab;

  // 收发邀请和回应状态。
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value!;
    final invitations = state.invitations
        .where((item) {
          final peer = _selected == 0 ? item.sender : item.recipient;
          return !state.has(Reaction.block, peer) &&
              (_selected == 0 ? item.recipient : item.sender) ==
                  state.currentId &&
              state.entry(item.entry) != null;
        })
        .toList()
        .reversed
        .toList();
    final focus = invitations.indexWhere(
      (item) => item.id == widget.focusInvitationId,
    );
    if (focus > 0) invitations.insert(0, invitations.removeAt(focus));
    return CommunityPage(
      title: '活动邀请',
      useTranslucentHeader: true,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(12, 9, 12, 0),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xbfffffff),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                for (final (index, title) in const ['收到的', '发出的'].indexed)
                  Expanded(
                    child: AppTapArea(
                      onTap: () => setState(() => _selected = index),
                      child: Container(
                        height: 39,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _selected == index
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          title,
                          style: TextStyle(
                            color: _selected == index ? forest : muted,
                            fontWeight: _selected == index
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: invitations.isEmpty
                ? const Empty('暂无活动邀请')
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final item in invitations)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildCard(context, state, item),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// 邀请详情和回应操作。
  Widget _buildCard(
    BuildContext context,
    CommunityState state,
    Invitation item,
  ) {
    final entry = state.entry(item.entry)!;
    final peer = _selected == 0 ? item.sender : item.recipient;
    final user = state.profile(peer);
    final status = switch (item.status) {
      InvitationStatus.pending => '待回应',
      InvitationStatus.accepted => '已确认',
      InvitationStatus.declined => '已婉拒',
      InvitationStatus.withdrawn => '已取消报名',
    };
    return Panel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Avatar(user, size: 32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      user?.name ?? '用户',
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _selected == 0 ? '邀请你同行' : '你发起了邀请',
                      style: const TextStyle(fontSize: 12, color: muted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: pale,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  status,
                  style: const TextStyle(color: forest, fontSize: 12),
                ),
              ),
            ],
          ),
          InvitationSummary(
            entry: entry,
            author: state.profile(entry.owner),
            showImage: entry.id == 'exhibit',
            onTap: () => openEntry(context, entry.id),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: [
              _buildAction('活动详情', () => openEntry(context, entry.id)),
              if (_selected == 0 &&
                  item.status == InvitationStatus.pending) ...[
                _buildAction(
                  '婉拒',
                  () => perform(
                    ref,
                    (repo) => repo.respond(item.id, InvitationStatus.declined),
                  ),
                ),
                _buildAction(
                  '接受邀请',
                  () => perform(
                    ref,
                    (repo) => repo.respond(item.id, InvitationStatus.accepted),
                  ),
                  primary: true,
                ),
              ] else
                _buildAction('打开会话', () => openChat(context, peer)),
            ],
          ),
        ],
      ),
    );
  }

  /// 各邀请状态的确认按钮保留原稿的填充和尺寸。
  Widget _buildAction(
    String label,
    VoidCallback onTap, {
    bool primary = false,
  }) => AppTapArea(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: primary ? null : const Color(0xffeaf2ee),
        gradient: primary
            ? const LinearGradient(
                colors: [Color(0xff12ffc0), Color(0xff15ff48)],
              )
            : null,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: primary ? ink : forest, fontSize: 12),
      ),
    ),
  );
}
