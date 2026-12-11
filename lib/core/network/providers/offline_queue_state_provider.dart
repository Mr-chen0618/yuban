import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../offline_queue/offline_queue_state.dart';
import 'offline_queue_provider.dart';

export 'offline_queue_storage_provider.dart';

/// 离线队列状态提供器
final offlineQueueStateProvider = StreamProvider<OfflineQueueState>((ref) {
  final manager = ref.watch(offlineQueueManagerProvider);
  return manager.stateStream;
});
