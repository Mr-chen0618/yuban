import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';

/// 记录主体与目标之间的一项互动。
class Link {
  const Link(this.kind, this.actor, this.target);

  factory Link.fromJson(Json json) => Link(
    (Reaction.fromValue(json['kind'] as String?) ??
        (throw const FormatException('未知kind编码'))),
    json['actor'] as String,
    json['target'] as String,
  );

  final Reaction kind;
  final String actor;
  final String target;

  /// 复制互动记录，保留未指定的关联字段。
  Link copyWith({Reaction? kind, String? actor, String? target}) =>
      Link(kind ?? this.kind, actor ?? this.actor, target ?? this.target);

  Json toJson() => {'kind': kind.value, 'actor': actor, 'target': target};
}
