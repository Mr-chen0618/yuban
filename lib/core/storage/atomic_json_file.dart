import 'dart:convert';
import 'dart:io';

import 'json_map.dart';

/// 串行协调同一路径，并通过同目录临时文件完整替换 JSON。
class AtomicJsonFile {
  const AtomicJsonFile(this.file);
  final File file;
  static final Map<String, Future<void>> _pending = {};

  /// 同一文件的读改写按顺序执行，失败后允许后续请求继续。
  Future<T> run<T>(Future<T> Function() work) {
    final path = file.absolute.path;
    final result = (_pending[path] ?? Future.value()).then((_) => work());
    final tail = result.then<void>((_) {}, onError: (Object _) {});
    _pending[path] = tail;
    tail.then((_) {
      if (identical(_pending[path], tail)) _pending.remove(path);
    });
    return result;
  }

  /// 持久化本次提交后的完整状态。
  Future<void> write(Json json) async {
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(json), flush: true);
    await temporary.rename(file.path);
  }
}
