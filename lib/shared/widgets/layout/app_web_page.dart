import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// 使用应用自己的标题栏，在页面内显示 HTTPS 文档。
class AppWebPage extends StatefulWidget {
  const AppWebPage({required this.title, required this.uri, super.key});

  final String title;
  final Uri uri;

  @override
  State<AppWebPage> createState() => _AppWebPageState();
}

/// 管理网页的加载状态及失败后的重试。
class _AppWebPageState extends State<AppWebPage> {
  WebViewController? _controller;
  bool _isStarting = false;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance == null) return;
    _load();
  }

  /// 先确认原生控制器可用，再挂载原生视图。
  Future<void> _load() async {
    if (_isStarting) return;
    _isStarting = true;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final controller = _controller ?? await _createController();
      if (!mounted) return;
      await controller.loadRequest(widget.uri);
      if (mounted && _controller == null) {
        setState(() => _controller = controller);
      }
    } on PlatformException {
      _showError();
    } on MissingPluginException {
      _showError();
    } finally {
      _isStarting = false;
    }
  }

  /// 配置网页渲染、应用内跳转和主文档失败处理。
  Future<WebViewController> _createController() async {
    final controller = WebViewController();
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (request) =>
            Uri.tryParse(request.url)?.scheme == 'https'
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        onPageFinished: (_) {
          if (mounted) setState(() => _isLoading = false);
        },
        onWebResourceError: (error) {
          // 子资源加载失败时保留已打开的正文。
          if (error.isForMainFrame != false) _showError();
        },
      ),
    );
    return controller;
  }

  /// 保留应用内返回入口，让用户可以重试。
  void _showError() {
    if (mounted) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return CommunityPage(
      title: widget.title,
      wallpaper: false,
      child: WebViewPlatform.instance == null
          ? const Center(child: Text('当前环境无法加载网页'))
          : Stack(
              fit: StackFit.expand,
              children: [
                if (controller != null) WebViewWidget(controller: controller),
                if (_isLoading)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: LinearProgressIndicator(),
                  ),
                if (_hasError)
                  ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('网页加载失败'),
                          TextButton(onPressed: _load, child: const Text('重试')),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
