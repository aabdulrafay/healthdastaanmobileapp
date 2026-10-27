import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/config/app_environment.dart';

/// Immutable configuration holding environment-specific values.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.appName,
  });

  /// Factory constructor that loads configuration passed via `--dart-define-from-file`.
  factory AppConfig.fromEnvironment() {
    const rawEnv = String.fromEnvironment('ENV_NAME', defaultValue: 'dev');
    final environment = AppEnvironment.fromString(rawEnv);

    // Default base URL fallback based on environment.
    // In web development mode, route through the local CORS reverse proxy to bypass browser restrictions.
    final defaultUrl = switch (environment) {
      AppEnvironment.dev =>
        kIsWeb ? 'http://localhost:3000/v1' : 'https://api.healthdastaan.com/v1',
      AppEnvironment.staging => 'https://api.healthdastaan.com/v1',
      AppEnvironment.prod => 'https://api.healthdastaan.com/v1',
    };

    const rawBaseUrl = String.fromEnvironment('API_BASE_URL');
    final apiBaseUrl = rawBaseUrl.isNotEmpty ? rawBaseUrl : defaultUrl;

    final appName = switch (environment) {
      AppEnvironment.dev => 'HealthDastaan Dev',
      AppEnvironment.staging => 'HealthDastaan Staging',
      AppEnvironment.prod => 'HealthDastaan',
    };

    return AppConfig(
      environment: environment,
      apiBaseUrl: apiBaseUrl,
      appName: appName,
    );
  }

  /// The active environment (dev, staging, prod).
  final AppEnvironment environment;

  /// The NestJS backend base REST URL (including /v1).
  final String apiBaseUrl;

  /// The application display name for this flavor.
  final String appName;

  bool get isDev => environment.isDev;
  bool get isStaging => environment.isStaging;
  bool get isProd => environment.isProd;
}

/// Global provider for [AppConfig].
final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});
