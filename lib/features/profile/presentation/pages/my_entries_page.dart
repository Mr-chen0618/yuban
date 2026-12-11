import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/data/model/community_state_model.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/pages/entry_editor_page.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/widgets/entry_tile_widget.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/enum/entries_view.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/figma_gradient_action_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/option_bar_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 展示用户活动、动态或收藏列表。
class MyEntriesPage extends ConsumerStatefulWidget {
  const MyEntriesPage(this.view, {super.key});
  final EntriesView view;
  @override
  ConsumerState<MyEntriesPage> createState() => _MyEntriesPageState();
}

/// 记录个人内容列表的选中筛选项。
class _MyEntriesPageState extends ConsumerState<MyEntriesPage> {
  int _current = 0;

  // 筛选及个人内容列表。
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value!;
    final (title, options, kind) = switch (widget.view) {
      EntriesView.activities => (
        '我的活动',
        const ['我参与的', '我发起的'],
        EntryKind.activity,
      ),
      EntriesView.posts => ('我的动态', const <String>[], EntryKind.post),
      EntriesView.saved => ('我的收藏', const <String>[], EntryKind.activity),
    };
    final entries = state.entries
        .where(
          (entry) =>
              (widget.view == EntriesView.saved || entry.kind == kind) &&
              state.canSee(entry) &&
              switch (widget.view) {
                EntriesView.activities =>
                  _current == 0
                      ? state.has(Reaction.join, entry.id) ||
                            state.invitations.any(
                              (invite) =>
                                  invite.entry == entry.id &&
                                  invite.recipient == state.currentId &&
                                  invite.status == InvitationStatus.pending,
                            )
                      : entry.owner == state.currentId,
                EntriesView.posts => entry.owner == state.currentId,
                EntriesView.saved => state.has(Reaction.save, entry.id),
              },
        )
        .toList();
    return CommunityPage(
      title: title,
      useTranslucentHeader: true,
      // 标题栏操作。
      actions: [
        if (widget.view == EntriesView.posts)
          IconButton(
            tooltip: kind == EntryKind.activity ? '发布活动' : '发布动态',
            onPressed: () => openPage(context, EntryEditor(kind)),
            icon: const Icon(Icons.add),
          ),
      ],
      child: Column(
        children: [
          if (options.isNotEmpty)
            OptionBar(
              options,
              _current,
              (index) => setState(() => _current = index),
            ),
          if (widget.view == EntriesView.activities)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, top: 5),
                child: SizedBox(
                  width: 82,
                  child: FigmaGradientAction(
                    '发布活动',
                    () => openPage(
                      context,
                      const EntryEditor(EntryKind.activity),
                    ),
                    height: 40,
                  ),
                ),
              ),
            ),
          Expanded(
            child: entries.isEmpty
                ? const Empty('暂无内容')
                : widget.view == EntriesView.posts
                ? _buildPostGrid(context, entries)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    children: [
                      for (final entry in entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: entry.kind == EntryKind.post
                              ? Panel(
                                  padding: EdgeInsets.zero,
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: Color(0xffdef6eb),
                                      child: Icon(
                                        Icons.favorite_border,
                                        color: Color(0xff126a49),
                                      ),
                                    ),
                                    title: Text(entry.title),
                                    subtitle: Text(
                                      entry.place.isEmpty
                                          ? '收藏动态'
                                          : '${entry.place} · 收藏动态',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => openEntry(context, entry.id),
                                  ),
                                )
                              : widget.view == EntriesView.activities
                              ? _buildActivityCard(context, state, entry)
                              : EntryTile(
                                  entry,
                                  state.profile(entry.owner),
                                  onTap: () => openEntry(context, entry.id),
                                ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// 个人动态截图将图片和单行标题直接放在两列网格。
  Widget _buildPostGrid(BuildContext context, List<Entry> entries) =>
      GridView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 230,
          mainAxisExtent: 222,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          return InkWell(
            onTap: () => openEntry(context, entry.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Art(entry.images.firstOrNull ?? ''),
                  ),
                ),
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          );
        },
      );

  /// 我的活动状态放在同一张卡片的底部。
  Widget _buildActivityCard(
    BuildContext context,
    CommunityState state,
    Entry entry,
  ) {
    final status = _activityStatus(state, entry);
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EntryTile(
            entry,
            state.profile(entry.owner),
            onTap: () => openEntry(context, entry.id),
          ),
          if (status != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 9),
              child: Text(
                status,
                style: const TextStyle(color: Color(0xff126a49), fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  /// 按邀请、历史活动和报名生成展示状态。
  String? _activityStatus(CommunityState state, Entry entry) {
    if (state.invitations.any(
      (invite) =>
          invite.entry == entry.id &&
          invite.recipient == state.currentId &&
          invite.status == InvitationStatus.pending,
    )) {
      return '待回应';
    }
    if (entry.completed) return '已完成';
    final start = DateTime.tryParse(entry.time);
    if (start != null && start.isBefore(DateTime.now())) return '已结束';
    if (state.has(Reaction.join, entry.id)) return '已报名';
    return null;
  }
}
