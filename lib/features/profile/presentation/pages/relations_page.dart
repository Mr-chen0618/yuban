import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/option_bar_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 展示关注、粉丝与搭子关系。
class RelationsPage extends ConsumerStatefulWidget {
  const RelationsPage({this.initial = 0, super.key});
  final int initial;
  @override
  ConsumerState<RelationsPage> createState() => _RelationsPageState();
}

/// 记录当前展示的关系类型。
class _RelationsPageState extends ConsumerState<RelationsPage> {
  late int _current = widget.initial;

  // 关系筛选及成员列表。
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value!;
    final profile = state.me!;
    final people = state.profiles.where((person) {
      final following = state.has(Reaction.follow, person.id);
      final follower = state.has(Reaction.follow, profile.id, person.id);
      return !state.has(Reaction.block, person.id) &&
          switch (_current) {
            0 => following,
            1 => follower,
            _ => following && follower,
          };
    });
    return CommunityPage(
      title: '我的关系',
      useTranslucentHeader: true,
      child: Column(
        children: [
          OptionBar(
            const ['关注', '粉丝', '搭子'],
            _current,
            (index) => setState(() => _current = index),
          ),
          Expanded(
            child: people.isEmpty
                ? const Empty('暂无关系')
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final person in people)
                        Panel(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            leading: Avatar(person),
                            title: Text(person.name),
                            subtitle: Text(person.tags.join(' · ')),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => openPerson(context, person.id),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
