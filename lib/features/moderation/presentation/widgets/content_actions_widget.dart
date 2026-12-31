import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/login_access.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/pages/entry_editor_page.dart';
import 'package:flutter_ios_youbanliao2/features/moderation/presentation/pages/report_page.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_confirmation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 按内容归属提供编辑、删除、拉黑和举报操作。
Future<void> showMore(
  BuildContext context,
  WidgetRef ref, {
  required String owner,
  Entry? entry,
}) async {
  if (!requireLogin(ref)) return;
  final state = ref.read(communityProvider).value;
  if (state == null) return;
  final mine = state.currentId == owner;
  final action = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    barrierColor: const Color(0xb3000000),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mine && entry != null) ...[
            ListTile(
              title: const Text('编辑', textAlign: TextAlign.center),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              title: const Text('删除', textAlign: TextAlign.center),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ] else if (!mine) ...[
            ListTile(
              title: const Text(
                '拉黑',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xffed6262)),
              ),
              onTap: () => Navigator.pop(context, 'block'),
            ),
            ListTile(
              title: const Text('举报', textAlign: TextAlign.center),
              onTap: () => Navigator.pop(context, 'report'),
            ),
          ],
          const SizedBox(
            height: 8,
            width: double.infinity,
            child: ColoredBox(color: Color(0xfff6f6f6)),
          ),
          ListTile(
            title: const Text('取消', textAlign: TextAlign.center),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  switch (action) {
    case 'edit' when entry != null:
      await openPage<String>(context, EntryEditor(entry.kind, entry: entry));
    case 'delete' when entry != null:
      final accepted = await confirmAction(context, '删除这条内容？', '删除');
      if (!context.mounted || !accepted) return;
      final done = await perform(ref, (r) => r.deleteEntry(entry.id));
      if (done && context.mounted) Navigator.pop(context);
    case 'block':
      final accepted = await confirmAction(context, '拉黑该用户？', '拉黑');
      if (!context.mounted || !accepted) return;
      final done = await perform(
        ref,
        (r) => r.setReaction(Reaction.block, owner, true),
      );
      if (done && context.mounted) Navigator.pop(context);
    case 'report':
      await openPage<void>(
        context,
        ReportPage(targetId: entry?.id ?? owner, isContent: entry != null),
      );
  }
}
