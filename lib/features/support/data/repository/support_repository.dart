import 'package:flutter_ios_youbanliao2/features/support/data/request-model/support_request_model.dart';

/// 咨询、反馈、认证和治理记录。
abstract interface class SupportRepository<T> {
  Future<T> submitSupport(SupportRequestModel request);
  Future<T> submit(String topic, String text);
}
