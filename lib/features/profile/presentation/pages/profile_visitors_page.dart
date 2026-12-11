import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 展示当前账号在本地演示库中的公开资料访客。
class ProfileVisitorsPage extends ConsumerWidget {
  const ProfileVisitorsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityProvider).value;
    final me = state?.currentId;
    if (state == null || me == null) {
      return const CommunityPage(title: '谁看过我', child: Empty('暂无访客'));
    }
    final visits = state.visitorsFor(me).toList();
    return CommunityPage(
      title: '谁看过我',
      child: visits.isEmpty
          ? const Empty('暂无访客')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: visits.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final visit = visits[index];
                final profile = state.profile(visit.author);
                return Panel(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: Avatar(profile),
                    title: Text(profile?.name ?? '用户'),
                    subtitle: Text(readableDate(visit.date)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openPerson(context, visit.author),
                  ),
                );
              },
            ),
    );
  }
}
