import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';

import 'profile_showcase_model.dart';

/// 用户公开资料与本地偏好。
class Profile {
  const Profile({
    required this.id,
    required this.name,
    this.bio = '',
    this.gender = '不公开',
    this.birthday = '',
    this.tags = const [],
    this.photo = '',
    this.city = '深圳',
    this.online = true,
    this.reminders = true,
    this.showcase,
    this.publicId,
  });

  factory Profile.fromJson(Json json) => Profile(
    id: json['id'] as String,
    name: json['name'] as String,
    bio: json['bio'] as String? ?? '',
    gender: json['gender'] as String? ?? '不公开',
    birthday: json['birthday'] as String? ?? '',
    tags: List<String>.unmodifiable(json['tags'] as List? ?? []),
    photo: json['photo'] as String? ?? '',
    city: json['city'] as String? ?? '深圳',
    online: json['online'] as bool? ?? true,
    reminders: json['reminders'] as bool? ?? true,
    publicId: json['publicId'] as String?,
    showcase: (json['showcase'] as Json?) == null
        ? null
        : ProfileShowcase.fromJson(json['showcase'] as Json),
  );

  final String id;
  final String name;
  final String bio;
  final String gender;
  final String birthday;
  final List<String> tags;
  final String photo;
  final String city;
  final bool online;
  final bool reminders;
  final ProfileShowcase? showcase;
  final String? publicId;

  /// 对外展示的资料编号，和用于登录的手机号分离。
  String get publicCode {
    if (publicId case final code?) return code;
    var hash = 0;
    for (final unit in id.codeUnits) {
      hash = (hash * 131 + unit) % 900000;
    }
    return (100000 + hash).toString();
  }

  Json toJson() => {
    'id': id,
    'name': name,
    'bio': bio,
    'gender': gender,
    'birthday': birthday,
    'tags': tags,
    'photo': photo,
    'city': city,
    'online': online,
    'reminders': reminders,
    if (publicId != null) 'publicId': publicId,
    if (showcase != null) 'showcase': showcase!.toJson(),
  };

  /// 以强类型字段更新资料，保留未提交的字段。
  Profile copyWith({
    String? name,
    String? bio,
    String? gender,
    String? birthday,
    List<String>? tags,
    String? photo,
    bool? online,
    bool? reminders,
    ProfileShowcase? showcase,
    String? publicId,
  }) => Profile(
    id: id,
    name: name ?? this.name,
    bio: bio ?? this.bio,
    gender: gender ?? this.gender,
    birthday: birthday ?? this.birthday,
    tags: tags == null ? this.tags : List.unmodifiable(tags),
    photo: photo ?? this.photo,
    city: city,
    online: online ?? this.online,
    reminders: reminders ?? this.reminders,
    showcase: showcase ?? this.showcase,
    publicId: publicId ?? this.publicId,
  );
}
