import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/login_access.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/pages/invite_editor_page.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/widgets/activity_poster_widget.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/presentation/pages/entry_editor_page.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/app_text_field.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/features/home/presentation/widgets/nearby_profile_card_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/option_sheet_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/refreshable_feed_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 展示当前活动和附近搭子。
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});
  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

/// 持有页面局部交互状态和输入控制器。
class _HomeViewState extends ConsumerState<HomeView> {
  static const filters = ['全部', '旅游', '户外', '美食', '学习', '健身', '娱乐'];
  int _selectedTab = 0;
  int _filter = 0;
  String _city = '深圳';
  String _search = '';
  final _searchInput = TextEditingController();

  @override
  void dispose() {
    _searchInput.dispose();
    super.dispose();
  }

  /// 通过现有 Repository 重新读取社区数据。
  Future<bool> _refresh() =>
      perform(ref, (repository) => repository.read(), loadingLabel: null);

  // 活动筛选及附近搭子列表。
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value!;
    final chosen = filters[_filter] == '健身' ? '运动' : filters[_filter];
    final entries = state.entries
        .where(
          (item) =>
              item.kind == EntryKind.activity &&
              !item.completed &&
              state.canSee(item) &&
              (state.profile(item.owner)?.city.startsWith(_city) ?? false) &&
              (_filter == 0 || item.category == chosen),
        )
        .toList();
    final people =
        state.profiles
            .where(
              (person) =>
                  person.id != state.currentId &&
                  person.name.isNotEmpty &&
                  !state.isBlockedWith(person.id) &&
                  person.city.startsWith(_city) &&
                  (_search.isEmpty ||
                      person.name.toLowerCase().contains(_search) ||
                      person.publicCode.contains(_search)),
            )
            .toList()
          ..sort(
            (left, right) => (left.showcase?.nearbyOrder ?? 99).compareTo(
              right.showcase?.nearbyOrder ?? 99,
            ),
          );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 5, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    _buildTab('此刻有局', 0),
                    const SizedBox(width: 15),
                    _buildTab('附近搭子', 1),
                  ],
                ),
              ),
              Flexible(
                child: Container(
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .78),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () async {
                          final choice = await pickOption(context, '选择城市', [
                            '深圳',
                            '广州',
                            '珠海',
                          ], _city);
                          if (mounted && choice != null) {
                            setState(() => _city = choice);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 9, right: 3),
                          child: Text(
                            '$_city⌄',
                            style: const TextStyle(fontSize: 11, color: ink),
                          ),
                        ),
                      ),
                      Expanded(
                        child: AppTextField(
                          controller: _searchInput,
                          onTap: () => setState(() => _selectedTab = 1),
                          onChanged: (value) => setState(() {
                            _selectedTab = 1;
                            _search = value.trim().toLowerCase();
                          }),
                          inputStyle: const TextStyle(fontSize: 12, color: ink),
                          inputDecoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 10,
                            ),
                            hintText: '搜索用户ID',
                            hintStyle: TextStyle(
                              fontSize: 11,
                              color: Color(0xff8c948d),
                            ),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: DesignIcon('home_search', size: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_selectedTab == 0) ...[
          _buildCategories(),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                RefreshableFeed(
                  key: ValueKey(('activities', _city, _filter)),
                  itemCount: entries.length,
                  onRefresh: _refresh,
                  empty: const Empty('暂无活动'),
                  builder: (context, visibleCount) => LayoutBuilder(
                    builder: (context, size) => GridView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: size.maxWidth > 580 ? 3 : 2,
                        mainAxisExtent: 248,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: visibleCount,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final joined = state.has(Reaction.join, entry.id);
                        return ActivityPoster(
                          entry,
                          onTap: () => openEntry(context, entry.id),
                          joined: joined,
                          count: state.count(Reaction.join, entry.id),
                          join: entry.owner == state.currentId
                              ? null
                              : () => performWithLogin(
                                  ref,
                                  (r) => r.setReaction(
                                    Reaction.join,
                                    entry.id,
                                    !joined,
                                  ),
                                ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  // 悬浮发布按钮覆盖在活动列表上。
                  bottom: 16,
                  child: Material(
                    color: const Color(0xff38ff8c),
                    shape: const CircleBorder(
                      side: BorderSide(color: Colors.white, width: 3),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => runWithLogin(
                        ref,
                        () => openPage(
                          context,
                          const EntryEditor(EntryKind.activity),
                        ),
                      ),
                      child: const SizedBox.square(
                        dimension: 49,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            DesignIcon('home_publish', size: 16),
                            Text(
                              '发布',
                              style: TextStyle(fontSize: 10, color: ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          Expanded(
            child: RefreshableFeed(
              key: ValueKey(('nearby', _city, _search)),
              itemCount: people.length,
              onRefresh: _refresh,
              empty: const Empty('没有找到符合条件的搭子'),
              builder: (context, visibleCount) => ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: visibleCount,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final profile = people[index];
                  return NearbyProfileCard(
                    profile: profile,
                    onOpen: () => openPerson(context, profile.id),
                    onInvite: () => runWithLogin(
                      ref,
                      () => openPage(context, InviteEditor(profile.id)),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// 活动分类筛选区。
  Widget _buildCategories() {
    const art = [
      'all',
      'travel',
      'outdoor',
      'food',
      'study',
      'fitness',
      'entertainment',
    ];
    return SizedBox(
      height: 39,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        itemBuilder: (context, index) => Material(
          color: _filter == index
              ? const Color(0xff333333)
              : const Color(0x10000000),
          borderRadius: BorderRadius.circular(23),
          child: InkWell(
            borderRadius: BorderRadius.circular(23),
            onTap: () => setState(() => _filter = index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 20,
                    child: ClipRect(
                      child: Transform.scale(
                        scale: 1.45,
                        child: Art(
                          'category_${art[index]}.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    filters[index],
                    style: TextStyle(
                      fontSize: 12,
                      color: _filter == index ? const Color(0xff38ff8c) : muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemCount: filters.length,
      ),
    );
  }

  /// 首页入口切换与选中样式。
  Widget _buildTab(String label, int value) => InkWell(
    onTap: () => setState(() => _selectedTab = value),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: value == _selectedTab ? 19 : 16,
              color: value == _selectedTab ? ink : muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          if (value == _selectedTab)
            const DesignIcon('home_tab_indicator', size: 20, height: 5)
          else
            const SizedBox(height: 5),
        ],
      ),
    ),
  );
}
