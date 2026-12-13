/// Centralized application metadata and runtime configuration.
class ApplicationConfig {
  const ApplicationConfig._();

  static const String appName = '趣约聊';
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
