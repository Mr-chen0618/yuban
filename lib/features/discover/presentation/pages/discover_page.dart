import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/login_access.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/pages/entry_editor_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/features/message/presentation/pages/notification_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/refreshable_feed_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/recommended_person_widget.dart';
import '../widgets/recommended_video_widget.dart';

/// 展示推荐、广场和关注内容。
class DiscoverView extends ConsumerStatefulWidget {
  const DiscoverView({super.key, required this.isActive});

  final bool isActive;
  @override
  ConsumerState<DiscoverView> createState() => _DiscoverViewState();
}

/// 保留发现页面的当前筛选项。
class _DiscoverViewState extends ConsumerState<DiscoverView> {
  static const _squareTab = 1;
  static const _followingTab = 2;

  // 视频顺序与模拟用户一一对应。
  static const _videoAuthors = [
    ('breeze', ''),
    ('moon', ''),
    ('poetry', ''),
    ('hill', ''),
    ('mint', '最近在找周末咖啡搭子，喜欢沿着街边小店慢慢逛。'),
    ('designer', '白天做设计，周末带相机出去走走。想找人一起看展。'),
  ];

  int _selection = 0;
  int _videoIndex = 0;
  final _videoPages = PageController();

  @override
  void dispose() {
    _videoPages.dispose();
    super.dispose();
  }

  /// 通过现有 Repository 重新读取社区数据。
  Future<bool> _refresh() =>
      perform(ref, (repository) => repository.read(), loadingLabel: null);

  /// 关注列表基于账号关系，游客点击时打开登录。
  void _selectTab(int index) {
    if (index == _followingTab && !requireLogin(ref)) return;
    setState(() => _selection = index);
  }

  // 发现筛选与推荐内容。
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value!;
    final selection = _selection == _followingTab && state.me == null
        ? _squareTab
        : _selection;
    final entries = state.entries
        .where(
          (item) =>
              item.kind == EntryKind.post &&
              state.canSee(item) &&
              (selection != _followingTab ||
                  state.has(Reaction.follow, item.owner)),
        )
        .toList();
    final recommendations = [
      for (final (index, (id, bio)) in _videoAuthors.indexed)
        if (state.profile(id) case final person?
            when person.id != state.currentId && !state.isBlockedWith(id))
          (index, person.bio.isEmpty ? person.copyWith(bio: bio) : person),
    ];
    final isFeatured = selection == 0;
    final canPlay =
        widget.isActive && (ModalRoute.isCurrentOf(context) ?? true);
    return Stack(
      fit: StackFit.expand,
      children: [
        // 推荐视频全幅上下切换，广场与关注保留两列卡片。
        if (isFeatured)
          if (recommendations.isEmpty)
            const Empty('暂无搭子推荐')
          else
            PageView.builder(
              controller: _videoPages,
              scrollDirection: Axis.vertical,
              itemCount: recommendations.length,
              onPageChanged: (index) => setState(() => _videoIndex = index),
              itemBuilder: (context, index) {
                final (videoIndex, person) = recommendations[index];
                final followed = state.has(Reaction.follow, person.id);
                return RecommendedPerson(
                  key: ValueKey(person.id),
                  person: person,
                  background: RecommendedVideo(
                    assetPath:
                        'assets/discover/recommendation_${videoIndex + 1}',
                    isActive:
                        canPlay &&
                        index ==
                            _videoIndex.clamp(0, recommendations.length - 1),
                  ),
                  followed: followed,
                  onLike: () => performWithLogin(
                    ref,
                    (repo) =>
                        repo.setReaction(Reaction.follow, person.id, !followed),
                  ),
                  onOpen: () => openPerson(context, person.id),
                );
              },
            )
        else
          Padding(
            padding: const EdgeInsets.only(top: 52),
            child: RefreshableFeed(
              key: ValueKey(selection),
              itemCount: entries.length,
              onRefresh: _refresh,
              empty: const Empty('暂无动态'),
              builder: (context, visibleCount) => GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 238,
                  mainAxisExtent: 243,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: visibleCount,
                itemBuilder: (context, index) => _buildPost(
                  context,
                  entries[index],
                  state.profile(entries[index].owner),
                ),
              ),
            ),
          ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _buildToolbar(selection, isFeatured),
        ),
      ],
    );
  }

  /// 平铺标签及原稿通知入口，继续提供发布动态操作。
  Widget _buildToolbar(int selection, bool isFeatured) => SizedBox(
    height: 52,
    child: Row(
      children: [
        const SizedBox(width: 16),
        for (final (index, label) in ['推荐', '广场', '关注'].indexed)
          InkWell(
            onTap: () => _selectTab(index),
            child: Padding(
              padding: const EdgeInsets.only(right: 10, top: 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isFeatured
                          ? Colors.white.withValues(
                              alpha: selection == index ? 1 : .7,
                            )
                          : selection == index
                          ? ink
                          : muted,
                      fontWeight: selection == index
                          ? FontWeight.w700
                          : FontWeight.w400,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (selection == index)
                    const DesignIcon('home_tab_indicator', size: 20, height: 5)
                  else
                    const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        const Spacer(),
        if (!isFeatured)
          IconButton(
            tooltip: '通知',
            icon: const DesignIcon('discover_notification_icon', size: 24),
            onPressed: () => runWithLogin(
              ref,
              () => openPage(context, const NotificationPage()),
            ),
          ),
        IconButton(
          tooltip: '发布动态',
          onPressed: () => runWithLogin(
            ref,
            () => openPage(context, const EntryEditor(EntryKind.post)),
          ),
          icon: Icon(
            Icons.add_circle_outline,
            color: isFeatured ? Colors.white : forest,
          ),
        ),
        const SizedBox(width: 3),
      ],
    ),
  );

  /// 原稿的图片、单行动态标题和作者信息按垂直顺序排列。
  Widget _buildPost(BuildContext context, Entry entry, Profile? author) =>
      InkWell(
        onTap: () => openEntry(context, entry.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Art(entry.images.firstOrNull ?? ''),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              entry.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: ink),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Avatar(author, size: 15),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    author?.name ?? '用户',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
        ),
      );
}
