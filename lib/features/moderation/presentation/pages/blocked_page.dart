import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 查看和解除已拉黑的用户。
class BlockedPage extends ConsumerWidget {
  const BlockedPage({super.key});
  // 黑名单记录与解除入口。
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityProvider).value!;
    final blocked = state.profiles
        .where((p) => state.has(Reaction.block, p.id))
        .toList();
    return CommunityPage(
      title: '黑名单',
      useTranslucentHeader: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 7, 12, 12),
        children: [
          if (blocked.isEmpty)
            const Empty('黑名单为空')
          else
            Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (index, profile) in blocked.indexed) ...[
                    if (index > 0)
                      const Divider(height: 1, color: Color(0xffe8eee9)),
                    ListTile(
                      leading: Avatar(profile),
                      title: Text(
                        profile.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        '已加入黑名单',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      trailing: TextButton(
                        onPressed: () => perform(
                          ref,
                          (r) =>
                              r.setReaction(Reaction.block, profile.id, false),
                        ),
                        child: const Text(
                          '解除拉黑',
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 10, 8, 0),
            child: Text(
              '黑名单中的用户无法向你发送消息或邀请。',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
