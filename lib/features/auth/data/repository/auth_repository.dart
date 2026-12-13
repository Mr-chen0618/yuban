/// 会话登录及退出。
abstract interface class AuthRepository<T> {
  /// 为指定手机号请求登录验证码。
  Future<void> requestLoginCode(String phone);

  /// 校验验证码并建立会话。
  Future<T> verifyLoginCode(String phone, String code);
  Future<T> signOut();

  /// 删除指定的当前本地账号、关联记录并结束会话。
  Future<T> deleteLocalAccount(String profileId);
}
