import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/device/device_info_service.dart';
import '../../core/network/headers/request_headers.dart';
import '../../core/network/providers/dio_interceptors_provider.dart';
import '../../core/network/providers/dio_provider.dart';
import '../../core/network/providers/network_providers.dart';
import '../../core/network/providers/offline_queue_provider.dart';
import '../presentation/session_gate_page.dart';
import '../config/app_globals.dart';
import 'application_runner.dart';

/// 应用启动入口：只负责启动顺序，不放业务逻辑。
class ApplicationBootstrapper {
  ApplicationBootstrapper._();

  static final ApplicationBootstrapper instance = ApplicationBootstrapper._();

  late final ProviderContainer _container;
  bool _bootstrapped = false;

  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;

    WidgetsFlutterBinding.ensureInitialized();

    await _initBase();
    _container = _initDependencies();
    await _container.read(offlineQueueManagerProvider).ready;
    _run(const CommunityHome());
  }

  Future<void> _initBase() async {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    globalPackageInfo = await PackageInfo.fromPlatform();
    globalDeviceId = await DeviceInfoService.getDeviceId() ?? '';
    RequestHeaders.clearCache();
  }

  ProviderContainer _initDependencies() {
    final container = ProviderContainer();

    // 先初始化网络状态，再初始化 Dio 和依赖 Dio 的模块。
    container.read(networkMonitorProvider);
    container.read(dioProvider);
    container.read(dioInterceptorsProvider);
    container.read(offlineQueueManagerProvider);

    return container;
  }

  void _run(Widget startPage) {
    runAppHandle(startPage, _container);
  }
}
