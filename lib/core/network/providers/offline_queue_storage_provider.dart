import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../offline_queue/offline_queue_storage.dart';

/// 离线队列存储提供器
final offlineQueueStorageProvider = Provider<OfflineQueueStorage>((ref) {
  return OfflineQueueStorage();
});
