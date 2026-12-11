import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// 选择照片并保存应用内副本。
class LocalMedia {
  const LocalMedia();

  Future<String?> pickPhoto() async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 88,
        requestFullMetadata: false,
      );
      if (photo == null) return null;
      final directory = await getApplicationSupportDirectory();
      final media = Directory('${directory.path}/community/media');
      await media.create(recursive: true);
      final file = await File(
        photo.path,
      ).copy('${media.path}/${const Uuid().v4()}.jpg');
      return file.path;
    } on PlatformException catch (error) {
      if (error.code.contains('access')) {
        throw const FormatException('请在系统设置中允许访问照片。');
      }
      rethrow;
    }
  }
}
