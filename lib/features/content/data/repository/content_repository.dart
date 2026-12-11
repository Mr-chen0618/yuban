import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';

/// 活动或动态内容写入及删除。
abstract interface class ContentRepository<T> {
  Future<T> saveEntry(Entry entry);
  Future<T> deleteEntry(String id);
}
