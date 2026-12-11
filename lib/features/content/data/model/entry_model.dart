import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';

/// 活动或动态的统一内容实体。
class Entry {
  const Entry({
    required this.id,
    required this.owner,
    required this.kind,
    required this.title,
    this.body = '',
    this.category = '',
    this.place = '',
    this.time = '',
    this.deadline = '',
    this.cost = '免费',
    this.capacity = 0,
    this.images = const [],
    this.private = false,
    this.date = '',
    this.cancellation = '',
    this.completed = false,
  });

  factory Entry.fromJson(Json json) => Entry(
    id: json['id'] as String,
    owner: json['owner'] as String,
    kind:
        (EntryKind.fromValue(json['kind'] as String?) ??
        (throw const FormatException('未知kind编码'))),
    title: json['title'] as String,
    body: json['body'] as String? ?? '',
    category: json['category'] as String? ?? '',
    place: json['place'] as String? ?? '',
    time: json['time'] as String? ?? '',
    deadline: json['deadline'] as String? ?? '',
    cost: json['cost'] as String? ?? '免费',
    capacity: json['capacity'] as int? ?? 0,
    images: List<String>.unmodifiable(json['images'] as List? ?? []),
    private: json['private'] as bool? ?? false,
    date: json['date'] as String? ?? '',
    cancellation: json['cancellation'] as String? ?? '',
    completed: json['completed'] as bool? ?? false,
  );

  final String id;
  final String owner;
  final EntryKind kind;
  final String title;
  final String body;
  final String category;
  final String place;
  final String time;
  final String deadline;
  final String cost;
  final int capacity;
  final List<String> images;
  final bool private;
  final String date;
  final String cancellation;
  final bool completed;

  /// 复制内容，保留稳定 ID。
  Entry copyWith({
    String? owner,
    String? title,
    String? body,
    String? category,
    String? place,
    String? time,
    String? deadline,
    String? cost,
    int? capacity,
    List<String>? images,
    bool? private,
    String? date,
    String? cancellation,
    bool? completed,
  }) => Entry(
    id: id,
    owner: owner ?? this.owner,
    kind: kind,
    title: title ?? this.title,
    body: body ?? this.body,
    category: category ?? this.category,
    place: place ?? this.place,
    time: time ?? this.time,
    deadline: deadline ?? this.deadline,
    cost: cost ?? this.cost,
    capacity: capacity ?? this.capacity,
    images: images == null ? this.images : List.unmodifiable(images),
    private: private ?? this.private,
    date: date ?? this.date,
    cancellation: cancellation ?? this.cancellation,
    completed: completed ?? this.completed,
  );

  Json toJson() => {
    'id': id,
    'owner': owner,
    'kind': kind.value,
    'title': title,
    'body': body,
    'category': category,
    'place': place,
    'time': time,
    'deadline': deadline,
    'cost': cost,
    'capacity': capacity,
    'images': images,
    'private': private,
    'date': date,
    'cancellation': cancellation,
    'completed': completed,
  };
}
