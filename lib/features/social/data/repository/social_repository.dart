import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';

/// 关系、内容互动及评论。
abstract interface class SocialRepository<T> {
  Future<T> setReaction(Reaction kind, String target, bool active);
  Future<T> comment(String entry, String text);
}
