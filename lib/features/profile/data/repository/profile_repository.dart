import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';

/// 资料和个人偏好更新。
abstract interface class ProfileRepository<T> {
  Future<T> saveProfile(Profile profile);

  /// 记录可查看的他人公开资料，刷新已有访客记录。
  Future<T> recordProfileVisit(String profileId);
  Future<T> updatePreferences({bool? online, bool? reminders});
}
