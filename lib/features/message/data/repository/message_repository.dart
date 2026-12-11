/// 会话消息写入。
abstract interface class MessageRepository<T> {
  Future<T> sendMessage(String recipient, String text);

  /// 将会话当前已收到的消息标记为已读。
  Future<T> markConversationRead(String peer);
}
