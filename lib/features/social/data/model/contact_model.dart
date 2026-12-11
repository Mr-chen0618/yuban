import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';

/// 保存一条交流或提交记录。
class Contact {
  const Contact(this.id, this.author, this.target, this.text, {this.date = ''});

  factory Contact.fromJson(Json json) => Contact(
    json['id'] as String,
    json['author'] as String,
    json['target'] as String,
    json['text'] as String,
    date: json['date'] as String? ?? '',
  );

  final String id;
  final String author;
  final String target;
  final String text;
  final String date;

  /// 复制交流记录，保留原记录 ID。
  Contact copyWith({
    String? author,
    String? target,
    String? text,
    String? date,
  }) => Contact(
    id,
    author ?? this.author,
    target ?? this.target,
    text ?? this.text,
    date: date ?? this.date,
  );

  Json toJson() => {
    'id': id,
    'author': author,
    'target': target,
    'text': text,
    'date': date,
  };
}
