/// 打包咨询或反馈的分类与联系方式，保留现有磁盘记录格式。
class SupportRequestModel {
  const SupportRequestModel({
    required this.message,
    required this.contact,
    this.feedbackType,
  });

  final String message;
  final String contact;
  final String? feedbackType;

  String get topic =>
      feedbackType == null ? 'support' : 'feedback:$feedbackType';

  String get content => [
    message.trim(),
    if (contact.trim().isNotEmpty) '联系方式 ${contact.trim()}',
  ].join('\n');
}
