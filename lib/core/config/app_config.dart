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
    var apiBaseUrl = rawBaseUrl.isNotEmpty ? rawBaseUrl : defaultUrl;

    // When running in a web browser locally on localhost/127.0.0.1, browsers strictly enforce CORS.
    // The remote cloud backend rejects requests originated from localhost origins.
    // In that local web runtime, redirect traffic through the local CORS reverse proxy (port 3000)
    // which forwards all calls to https://api.healthdastaan.com.
    if (kIsWeb) {
      final host = Uri.base.host;
      if (host == 'localhost' || host == '127.0.0.1') {
        if (!apiBaseUrl.contains('localhost:3000') &&
            !apiBaseUrl.contains('127.0.0.1:3000')) {
          apiBaseUrl = 'http://localhost:3000/v1';
        }
      }
    }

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
