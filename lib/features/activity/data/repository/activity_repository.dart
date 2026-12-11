import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';

/// 活动邀请与回应。
abstract interface class ActivityRepository<T> {
  Future<T> invite(String entry, String recipient);
  Future<T> respond(String invitation, InvitationStatus status);
}
