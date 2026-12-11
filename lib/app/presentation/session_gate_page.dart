import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/main_tabs_widget.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_ios_youbanliao2/features/auth/presentation/pages/onboarding_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_confirmation.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/primary_button_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 根据会话状态选择登录、完善资料或主界面。
class CommunityHome extends ConsumerWidget {
  const CommunityHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(communityProvider)
      .when(
        data: (data) {
          final profile = data.me;
          if (profile == null) return const LoginPage();
          if (profile.name.isEmpty) return OnboardingPage(profile);
          return CommunityTabs(key: ValueKey(profile.id));
        },
        error: (error, _) => CommunityPage(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('本地数据暂时无法读取'),
                  const SizedBox(height: 12),
                  Primary('重试', () => ref.invalidate(communityProvider)),
                  TextButton(
                    onPressed: () async {
                      final confirmed = await confirmAction(
                        context,
                        '重置应用数据？此设备上的修改将被清除。',
                        '重置',
                      );
                      if (context.mounted && confirmed) {
                        await perform(ref, (r) => r.reset());
                      }
                    },
                    child: const Text('重置应用数据'),
                  ),
                ],
              ),
            ),
          ),
        ),
        loading: () => const CommunityPage(
          child: Center(child: CircularProgressIndicator(color: forest)),
        ),
      );
}
