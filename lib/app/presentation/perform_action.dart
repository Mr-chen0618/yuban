import 'package:flutter_ios_youbanliao2/app/data/model/community_state_model.dart';
import 'package:flutter_ios_youbanliao2/app/data/repository/community_repository.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_toast.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/loading_overlay.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 将 Repository 结果转换为界面更新和错误反馈。
Future<bool> perform(
  WidgetRef ref,
  Future<CommunityState> Function(CommunityRepository) action, {
  String? loadingLabel = '处理中…',
}) async {
  final context = ref.context;
  try {
    final controller = ref.read(communityProvider.notifier);
    final updated = await (loadingLabel == null
        ? controller.run(action)
        : LoadingOverlay.during(
            context,
            () => controller.run(action),
            label: loadingLabel,
          ));
    if (updated.mediaCleanupPending) {
      AppToast.show('更改已保存，部分照片将在下次读取时重试清理。');
    }
    return true;
  } catch (error) {
    if (context.mounted) AppToast.showError(error);
    return false;
  }
}
