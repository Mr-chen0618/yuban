/// 用户动作的稳定磁盘编码。
enum Reaction {
  like('like'),
  save('save'),
  join('join'),
  follow('follow'),
  block('block');

  const Reaction(this.value);

  /// 保持 JSON 与后端约定一致的编码。
  final String value;

  /// 未识别值返回空，交由读取方决定恢复策略。
  static Reaction? fromValue(String? value) =>
      values.where((item) => item.value == value).firstOrNull;
}
