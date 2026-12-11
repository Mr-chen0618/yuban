import 'package:flutter_ios_youbanliao2/features/activity/data/repository/activity_repository.dart';
import 'package:flutter_ios_youbanliao2/features/auth/data/repository/auth_repository.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/repository/content_repository.dart';
import 'package:flutter_ios_youbanliao2/features/message/data/repository/message_repository.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/repository/profile_repository.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/repository/social_repository.dart';
import 'package:flutter_ios_youbanliao2/features/support/data/repository/support_repository.dart';

import '../model/community_state_model.dart';

/// 将各领域契约装配到同一提交快照；应用层可整体替换数据实现。
abstract interface class CommunityRepository
    implements
        AuthRepository<CommunityState>,
        ProfileRepository<CommunityState>,
        ContentRepository<CommunityState>,
        SocialRepository<CommunityState>,
        MessageRepository<CommunityState>,
        SupportRepository<CommunityState>,
        ActivityRepository<CommunityState> {
  /// 读取会话与最新业务视图。
  Future<CommunityState> read();

  /// 恢复演示种子。
  Future<CommunityState> reset();
}
