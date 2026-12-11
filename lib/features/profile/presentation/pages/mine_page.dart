import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/message/presentation/pages/notification_page.dart';
import 'package:flutter_ios_youbanliao2/features/moderation/presentation/pages/blocked_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/enum/entries_view.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/my_entries_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/relations_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/settings_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/verification_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/features/support/presentation/pages/support_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/figma_sprite_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 按「我的」画板显示当前账户资料卡、真实关系统计和个人功能入口。
class MineView extends ConsumerWidget {
  const MineView({super.key});

  static const _items = <(String, Widget, Offset)>[
    ('我的活动', MyEntriesPage(EntriesView.activities), Offset(-10.72, -12.52)),
    ('我的动态', MyEntriesPage(EntriesView.posts), Offset(-62.02, -12.52)),
    ('设置', SettingsPage(), Offset(-112.59, -12.52)),
    ('联系客服', SupportPage(), Offset(-164.55, -11.78)),
    ('意见反馈', SupportPage(feedback: true), Offset(-9.56, -63.05)),
    ('黑名单', BlockedPage(), Offset(-61.54, -63.34)),
    ('我的收藏', MyEntriesPage(EntriesView.saved), Offset(-112.65, -64.34)),
    ('通知中心', NotificationPage(), Offset(-164.04, -62.76)),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityProvider).value!;
    final me = state.me!;
    final verified = state.hasDemoVerification(me.id);
    final followed = state.links
        .where(
          (link) =>
              link.kind == Reaction.follow &&
              link.actor == me.id &&
              !state.has(Reaction.block, link.target),
        )
        .length;
    final followers = state.links
        .where(
          (link) =>
              link.kind == Reaction.follow &&
              link.target == me.id &&
              !state.has(Reaction.block, link.actor),
        )
        .length;
    final friends = state.profiles
        .where(
          (person) =>
              state.has(Reaction.follow, person.id) &&
              state.has(Reaction.follow, me.id, person.id) &&
              !state.has(Reaction.block, person.id),
        )
        .length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 7, 4, 17),
          child: Text(
            '我的',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
        // 原稿第一张卡仅显示头像、昵称、公开编号以及三种关系。
        _buildCard(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 17, 14, 8),
                child: Row(
                  spacing: 11,
                  children: [
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Avatar(me, size: 56),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 5,
                        children: [
                          Text(
                            me.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              color: ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'ID：${me.publicCode}',
                            style: const TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ),
                    _buildAction(
                      '编辑资料',
                      () => openPage(context, const EditProfilePage()),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _buildCount(context, '关注', followed, 0),
                  _buildCount(context, '粉丝', followers, 1),
                  _buildCount(context, '搭子', friends, 2),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
            child: AppTapArea(
              onTap: () => openPage(context, const VerificationPage()),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        const Text(
                          '实名认证',
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          verified ? '已认证' : '尚未认证',
                          style: const TextStyle(
                            color: Color(0xff765c4d),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildAction(
                    '查看认证 ›',
                    () => openPage(context, const VerificationPage()),
                    accessibleLabel: '查看认证',
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // 两行彩色功能图标使用原稿精灵图。
        _buildCard(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: LayoutBuilder(
              builder: (context, size) => Wrap(
                runSpacing: 16,
                children: [
                  for (final (label, page, offset) in _items)
                    AppTapArea(
                      onTap: () => openPage(context, page, name: 'mine/$label'),
                      child: SizedBox(
                        width: size.maxWidth / 4,
                        child: Column(
                          spacing: 8,
                          children: [
                            FigmaSprite(
                              asset: 'my_accent.png',
                              viewport: 32,
                              spriteSize: const Size(206.22, 103.11),
                              offset: offset,
                            ),
                            Text(
                              label,
                              style: const TextStyle(fontSize: 12, color: ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 白色功能卡维持画板圆角和间距。
  Widget _buildCard({required Widget child}) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );

  /// 资料卡上的原稿渐变操作按钮。
  Widget _buildAction(
    String label,
    VoidCallback onTap, {
    String? accessibleLabel,
  }) => Semantics(
    label: accessibleLabel,
    button: true,
    child: AppTapArea(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 74, minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            colors: [Color(0xff12ffc0), Color(0xff15ff48)],
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );

  /// 数量来自关系数据，点击切换至对应关系分类。
  Widget _buildCount(
    BuildContext context,
    String title,
    int count,
    int initial,
  ) => Expanded(
    child: AppTapArea(
      onTap: () => openPage(context, RelationsPage(initial: initial)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          spacing: 4,
          children: [
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 20,
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(title, style: const TextStyle(fontSize: 12, color: muted)),
          ],
        ),
      ),
    ),
  );
}
