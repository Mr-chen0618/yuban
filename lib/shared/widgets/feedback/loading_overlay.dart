import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Global loading overlay based on flutter_easyloading.
class LoadingOverlay {
  static LoadingOverlay? _instance;
  static bool _configured = false;

  static LoadingOverlay get instance => _resolve();

  static dynamic _status = EasyLoadingStatus.dismiss;

  static LoadingOverlay _resolve() {
    _instance ??= LoadingOverlay();
    if (_configured) return _instance!;

    _configured = true;
    EasyLoading.instance.radius = 20.r;
    EasyLoading.instance.backgroundColor = Colors.black;
    EasyLoading.instance.contentPadding = EdgeInsets.zero;
    EasyLoading.instance.maskType = EasyLoadingMaskType.black;
    EasyLoading.addStatusCallback((status) {
      _status = status;
    });
    return _instance!;
  }

  /// 在用户提交期间拦截触摸，操作完成或离开当前路由后清除。
  static Future<T> during<T>(
    BuildContext context,
    Future<T> Function() action, {
    String label = '处理中…',
  }) async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return action();
    final route = ModalRoute.of(context);
    final entry = OverlayEntry(
      builder: (_) => Stack(
        fit: StackFit.expand,
        children: [
          ModalBarrier(
            color: Colors.black38,
            dismissible: false,
            semanticsLabel: label,
          ),
          Center(
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    Text(label),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    overlay.insert(entry);
    var isVisible = true;

    late final AnimationStatusListener onRouteAnimation;
    void close() {
      if (!isVisible) return;
      isVisible = false;
      route?.animation?.removeStatusListener(onRouteAnimation);
      entry.remove();
      entry.dispose();
    }

    onRouteAnimation = (status) {
      if (status == AnimationStatus.reverse) close();
    };
    // 请求仍在执行时返回页面，也要移除遮罩。
    route?.animation?.addStatusListener(onRouteAnimation);
    try {
      return await action();
    } finally {
      close();
    }
  }

  /// Shows the global loading overlay.
  void show({bool? dismissOnTap}) {
    if (_status == EasyLoadingStatus.dismiss) {
      EasyLoading.instance.indicatorWidget = Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.all(Radius.circular(20.r)),
        ),
        height: 120.r,
        width: 120.r,
        child: const Center(child: CircularProgressIndicator()),
      );
      EasyLoading.show(dismissOnTap: dismissOnTap);
    }
  }

  /// Dismisses the global loading overlay.
  void dismiss({Duration? duration}) {
    Future.delayed(duration ?? const Duration(milliseconds: 500)).then((value) {
      EasyLoading.dismiss();
    });
  }
}
