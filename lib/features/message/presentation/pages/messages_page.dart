import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/pages/invitation_page.dart';
import 'notification_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/profile_visitors_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/figma_sprite_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 按消息首页原稿展示四个入口、会话摘要和真实未读数量。
class MessagesView extends ConsumerWidget {
  const MessagesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityProvider).value!;
    final ordered = state.latestConversations.entries;
    final invitations = state.invitations
        .where(
          (invite) =>
              invite.recipient == state.currentId &&
              invite.status == InvitationStatus.pending &&
              !state.has(Reaction.block, invite.sender),
        )
        .length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 16),
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 12, bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '消息',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 6, top: 1),
                child: DesignIcon('home_tab_indicator', size: 20, height: 5),
              ),
            ],
          ),
        ),
        // 四个入口直接使用原稿彩色图标。
        Row(
          children: [
            _buildShortcut(
              '通知',
              0,
              () => openPage(context, const NotificationPage()),
            ),
            _buildShortcut(
              '互动消息',
              1,
              () =>
                  openPage(context, const NotificationPage(interactive: true)),
            ),
            _buildShortcut(
              '活动邀请',
              2,
              () => openPage(context, const InvitationPage()),
              badge: invitations,
            ),
            _buildShortcut(
              '谁看过我',
              3,
              () => openPage(context, const ProfileVisitorsPage()),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (ordered.isEmpty) const Empty('暂无会话'),
        for (final thread in ordered)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: AppTapArea(
              onTap: () => openChat(context, thread.key),
              child: Row(
                spacing: 12,
                children: [
                  Badge(
                    isLabelVisible: state.unreadFrom(thread.key) > 0,
                    label: Text(
                      state.unreadFrom(thread.key) > 99
                          ? '99+'
                          : '${state.unreadFrom(thread.key)}',
                    ),
                    backgroundColor: const Color(0xffff4d50),
                    child: Avatar(state.profile(thread.key), size: 52),
                  ),
                  Expanded(
                    child: Container(
                      height: 76,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0xffeeeae4)),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 4,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  state.profile(thread.key)?.name ?? '用户',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xff333333),
                                  ),
                                ),
                              ),
                              if (DateTime.tryParse(thread.value.date)
                                  case final date?)
                                Text(
                                  '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    color: Color(0xffcfd5da),
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            thread.value.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xff666666),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// 使用原稿的纵向精灵图裁剪位置，而非通用线条图标。
  Widget _buildShortcut(
    String title,
    int index,
    VoidCallback tap, {
    int badge = 0,
  }) {
    const offsets = [0.0, 83.74, 166.7, 249.48];
    return Expanded(
      child: AppTapArea(
        onTap: tap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Badge(
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              child: FigmaSprite(
                asset: 'message_quick_action_sprite.png',
                viewport: 52,
                spriteSize: const Size(367.059, 794.529),
                offset: Offset(-15.297, -147.588 - offsets[index]),
                circular: true,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Color(0xff333333)),
            ),
          ],
        ),
      ),
    );
  }
}
