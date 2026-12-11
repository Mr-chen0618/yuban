/// 活动邀请状态的稳定磁盘编码。
enum InvitationStatus {
  pending('pending'),
  accepted('accepted'),
  declined('declined'),
  withdrawn('withdrawn');

  const InvitationStatus(this.value);

  /// 保持 JSON 与后端约定一致的编码。
  final String value;

  /// 未识别值返回空，交由读取方决定恢复策略。
  static InvitationStatus? fromValue(String? value) =>
      values.where((item) => item.value == value).firstOrNull;
}
