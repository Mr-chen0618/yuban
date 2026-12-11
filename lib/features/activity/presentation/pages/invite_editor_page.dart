import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/widgets/invitation_summary_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/pages/entry_editor_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/primary_button_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 选择已发布活动并发起邀请。
class InviteEditor extends ConsumerStatefulWidget {
  const InviteEditor(this.peer, {super.key});
  final String peer;
  @override
  ConsumerState<InviteEditor> createState() => _InviteEditorState();
}

/// 保留选中的活动和异步提交状态。
class _InviteEditorState extends ConsumerState<InviteEditor> {
  String? _selection;
  bool _isSending = false;

  /// 提交当前操作并等待落盘。
  Future<void> _send() async {
    final id = _selection;
    if (id == null || _isSending) return;
    setState(() => _isSending = true);
    final done = await perform(ref, (r) => r.invite(id, widget.peer));
    if (!mounted) return;
    if (done) {
      Navigator.pop(context);
    } else {
      setState(() => _isSending = false);
    }
  }

  // 活动选项及发送操作。
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value!;
    final own = state.entries
        .where(
          (entry) =>
              entry.owner == state.currentId &&
              entry.kind == EntryKind.activity,
        )
        .toList();
    return CommunityPage(
      title: '发起邀请',
      useTranslucentHeader: true,
      bottom: AppTapArea(
        onTap: _selection == null || _isSending ? null : _send,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xff12ffc0), Color(0xff15ff48)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Text(
            '发送邀请',
            style: TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
        children: [
          Text(
            '选一个你发布的活动，邀请${state.profile(widget.peer)?.name ?? '该用户'}同行。',
            style: const TextStyle(fontSize: 13, color: muted),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                const Text(
                  '我发布的活动',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                if (own.isEmpty) ...[
                  const Empty('还没有可邀请的活动'),
                  Primary(
                    '发布活动',
                    () => openPage(
                      context,
                      const EntryEditor(EntryKind.activity),
                    ),
                  ),
                ],
                for (final entry in own)
                  InvitationSummary(
                    entry: entry,
                    author: state.me,
                    selected: _selection == entry.id,
                    onTap: () => setState(() => _selection = entry.id),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
