import 'package:flutter_ios_youbanliao2/core/storage/json_map.dart';

/// 用户公开相册和搭子资料的展示字段。
class ProfileShowcase {
  const ProfileShowcase({
    this.gallery = const [],
    this.nearbyGallery = const [],
    this.nearbyAvatar = '',
    this.statureLabel = '',
    this.nearbyOrder = 99,
    this.galleryLabels = const [],
    this.basics = const [],
    this.preferences = const [],
    this.preferenceNote = '',
    this.availability = '',
    this.ageLabel = '',
    this.verified = false,
    this.cardImages = const {},
    this.cardTitles = const {},
    this.cardPlaces = const {},
  });

  factory ProfileShowcase.fromJson(Json json) => ProfileShowcase(
    gallery: List<String>.unmodifiable(json['gallery'] as List? ?? []),
    nearbyGallery: List<String>.unmodifiable(
      json['nearbyGallery'] as List? ?? [],
    ),
    nearbyAvatar: json['nearbyAvatar'] as String? ?? '',
    statureLabel: json['statureLabel'] as String? ?? '',
    nearbyOrder: json['nearbyOrder'] as int? ?? 99,
    galleryLabels: List<String>.unmodifiable(
      json['galleryLabels'] as List? ?? [],
    ),
    basics: List<String>.unmodifiable(json['basics'] as List? ?? []),
    preferences: List<String>.unmodifiable(json['preferences'] as List? ?? []),
    preferenceNote: json['preferenceNote'] as String? ?? '',
    availability: json['availability'] as String? ?? '',
    ageLabel: json['ageLabel'] as String? ?? '',
    verified: json['verified'] as bool? ?? false,
    cardImages: Map<String, String>.unmodifiable(
      json['cardImages'] as Map? ?? {},
    ),
    cardTitles: Map<String, String>.unmodifiable(
      json['cardTitles'] as Map? ?? {},
    ),
    cardPlaces: Map<String, String>.unmodifiable(
      json['cardPlaces'] as Map? ?? {},
    ),
  );

  final List<String> gallery;
  final List<String> nearbyGallery;
  final String nearbyAvatar;
  final String statureLabel;
  final int nearbyOrder;
  final List<String> galleryLabels;
  final List<String> basics;
  final List<String> preferences;
  final String preferenceNote;
  final String availability;
  final String ageLabel;
  final bool verified;
  final Map<String, String> cardImages;
  final Map<String, String> cardTitles;
  final Map<String, String> cardPlaces;

  /// 对应公开资料的稳定磁盘编码。
  Json toJson() => {
    'gallery': gallery,
    'nearbyGallery': nearbyGallery,
    'nearbyAvatar': nearbyAvatar,
    'statureLabel': statureLabel,
    'nearbyOrder': nearbyOrder,
    'galleryLabels': galleryLabels,
    'basics': basics,
    'preferences': preferences,
    'preferenceNote': preferenceNote,
    'availability': availability,
    'ageLabel': ageLabel,
    'verified': verified,
    'cardImages': cardImages,
    'cardTitles': cardTitles,
    'cardPlaces': cardPlaces,
  };

  /// 复制资料并替换照片组，保留与图片对应的说明。
  ProfileShowcase copyWith({
    List<String>? gallery,
    List<String>? galleryLabels,
  }) => ProfileShowcase(
    gallery: gallery == null ? this.gallery : List.unmodifiable(gallery),
    galleryLabels: galleryLabels == null
        ? this.galleryLabels
        : List.unmodifiable(galleryLabels),
    basics: basics,
    preferences: preferences,
    preferenceNote: preferenceNote,
    nearbyGallery: nearbyGallery,
    nearbyAvatar: nearbyAvatar,
    statureLabel: statureLabel,
    nearbyOrder: nearbyOrder,
    availability: availability,
    ageLabel: ageLabel,
    verified: verified,
    cardImages: cardImages,
    cardTitles: cardTitles,
    cardPlaces: cardPlaces,
  );
}
