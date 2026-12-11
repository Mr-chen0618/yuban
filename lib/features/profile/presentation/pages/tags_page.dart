import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/figma_gradient_action_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 选择和保存个人兴趣标签。
class TagsPage extends ConsumerStatefulWidget {
  const TagsPage(this.initial, {super.key});
  final List<String> initial;
  @override
  ConsumerState<TagsPage> createState() => _TagsPageState();
}

/// 记录当前兴趣分类及待保存标签。
class _TagsPageState extends ConsumerState<TagsPage> {
  late final _selected = widget.initial.toSet();
  int _group = 1;
  static const groups = ['美食', '休闲爱好', '运动娱乐', '个性日常'];
  static const choices = [
    ['美食', '火锅', '探店', '手冲咖啡', '甜品'],
    [
      '看展',
      '散步',
      '徒步',
      '摄影',
      '旅行',
      '露营',
      '看电影',
      '逛书店',
      '逛市集',
      '手作',
      '听现场',
      '看日出',
    ],
    ['羽毛球', '游泳', '骑行', '跑步', '篮球', '桌游'],
    ['慢热', '早起', '胶片摄影', '城市散步'],
  ];

  static const _maxTags = 10;
  bool _isSaving = false;

  /// 保存当前账号的已选标签，等落盘后返回。
  Future<void> _save() async {
    if (_isSaving) return;
    final profile = ref.read(communityProvider).value!.me!;
    setState(() => _isSaving = true);
    final done = await perform(
      ref,
      (r) => r.saveProfile(profile.copyWith(tags: _selected.toList())),
    );
    if (!mounted) return;
    if (done) {
      Navigator.pop(context);
    } else {
      setState(() => _isSaving = false);
    }
  }

  /// 只更新本地草稿，已达上限时仍可移除。
  void _toggle(String tag) {
    if (_selected.contains(tag)) {
      setState(() => _selected.remove(tag));
    } else if (_selected.length < _maxTags) {
      setState(() => _selected.add(tag));
    }
  }

  @override
  Widget build(BuildContext context) => CommunityPage(
    title: '个人标签',
    useTranslucentHeader: true,
    bottom: FigmaGradientAction('保存标签', _isSaving ? null : _save, height: 44),
    child: ListView(
      padding: const EdgeInsets.only(top: 4),
      children: [
        _buildBanner(),
        _buildCategories(),
        // 原稿圆形标签三行排列，可水平浏览其他标签。
        SizedBox(
          height: 240,
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            scrollDirection: Axis.horizontal,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisExtent: 72,
              mainAxisSpacing: 13,
              crossAxisSpacing: 7,
            ),
            itemCount: choices[_group].length,
            itemBuilder: (_, index) => _buildTag(choices[_group][index]),
          ),
        ),
        _buildSelected(),
      ],
    ),
  );

  /// 使用原稿图标精灵的标签视窗。
  Widget _buildBanner() => Container(
    margin: const EdgeInsets.symmetric(horizontal: 14),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xbffffffF),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: pale,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Stack(
            children: [
              Positioned(
                left: -122.3,
                top: -43,
                width: 177.391,
                height: 88.688,
                child: Art('selector_header_icons_sprite.png'),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            '选一些感兴趣的标签，让搭子更了解你。',
            style: TextStyle(fontSize: 12, color: muted),
          ),
        ),
      ],
    ),
  );

  /// 分组使用原稿的平铺文本标签。
  Widget _buildCategories() => SizedBox(
    height: 52,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const SizedBox(width: 14),
      itemBuilder: (_, index) => InkWell(
        onTap: () => setState(() => _group = index),
        child: Center(
          child: Text(
            groups[index],
            style: TextStyle(
              color: _group == index ? forest : muted,
              fontSize: 12,
              fontWeight: _group == index ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    ),
  );

  /// 当前选中状态使用原稿的浅绿圆形。
  Widget _buildTag(String tag) {
    final selected = _selected.contains(tag);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: ShapeDecoration(
            color: selected ? null : Colors.white,
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xffc9fae9), Color(0xff9ff1d5)],
                  )
                : null,
            shape: const CircleBorder(),
          ),
          child: InkWell(
            onTap: () => _toggle(tag),
            child: Center(
              child: Text(
                tag,
                style: const TextStyle(
                  fontSize: 14,
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 已选条目可直接删除，剩余数量由同一草稿派生。
  Widget _buildSelected() => Container(
    margin: const EdgeInsets.fromLTRB(14, 11, 14, 16),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      spacing: 7,
      children: [
        Text(
          '已选 ${_selected.length} 个，还可选 ${(_maxTags - _selected.length).clamp(0, _maxTags)} 个',
          style: const TextStyle(fontSize: 12, color: muted),
        ),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final tag in _selected)
              Material(
                color: const Color(0xffdef6eb),
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _toggle(tag),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 7,
                    ),
                    child: Text(
                      '$tag ×',
                      style: const TextStyle(fontSize: 12, color: forest),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
