import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/legal_document.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/moderation/presentation/pages/blocked_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_confirmation.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 管理个人偏好、黑名单和登录会话。
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(communityProvider).value?.me;
    if (me == null) return const SizedBox.shrink();
    return CommunityPage(
      title: '设置与隐私',
      useTranslucentHeader: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 7, 12, 14),
        children: [
          // 活动通知设置沿用原稿的独立白色卡片。
          _buildGroup([
            _buildActivityNotifications(
              me.reminders,
              (value) => perform(
                ref,
                (repo) => repo.updatePreferences(reminders: value),
              ),
            ),
          ]),
          const SizedBox(height: 11),
          // 协议与登录页共用同一份在线文档。
          _buildGroup([
            for (final document in LegalDocument.values)
              ListTile(
                title: Text(document.title),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: muted,
                  size: 18,
                ),
                onTap: () => document.open(context),
              ),
          ]),
          const SizedBox(height: 11),
          // 管理黑名单并退出当前会话。
          _buildGroup([
            ListTile(
              title: const Text('黑名单'),
              subtitle: const Text(
                '管理无法联系你的用户',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              trailing: const Icon(Icons.chevron_right, color: muted, size: 18),
              onTap: () => openPage(context, const BlockedPage()),
            ),
            ListTile(
              title: const Text('退出登录'),
              trailing: const Icon(Icons.chevron_right, color: muted, size: 18),
              onTap: () async {
                final accepted = await confirmAction(context, '退出登录？', '退出');
                if (context.mounted &&
                    accepted &&
                    await perform(ref, (repo) => repo.signOut()) &&
                    context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
            ),
          ]),
        ],
      ),
    );
  }

  /// 将相关操作放入同一张卡片。
  Widget _buildGroup(List<Widget> rows) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const Divider(height: 1, color: Color(0xffe8eee9)),
          row,
        ],
      ],
    ),
  );

  /// 展示邀请通知开关及其作用范围。
  Widget _buildActivityNotifications(bool value, ValueChanged<bool> change) =>
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 51),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('活动通知', style: TextStyle(fontSize: 14, color: ink)),
                    Text(
                      '在通知中心显示活动邀请结果',
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                  ],
                ),
              ),
              Transform.scale(
                scale: .77,
                alignment: Alignment.centerRight,
                child: CupertinoSwitch(
                  value: value,
                  onChanged: change,
                  activeTrackColor: const Color(0xff10cb80),
                  inactiveTrackColor: const Color(0xffdcf8e8),
                ),
              ),
            ],
          ),
        ),
      );
}
