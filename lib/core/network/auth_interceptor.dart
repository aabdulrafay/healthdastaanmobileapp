import 'package:dio/dio.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';

/// Interceptor stub for attaching auth headers and handling 401 token refresh.
/// (Full authentication will be wired in future auth feature milestones).
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required this.tokenStorage});

  final TokenStorage tokenStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Check if token exists and attach Authorization header
    final token = await tokenStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Stub: 401 Unauthorized token refresh logic
    if (err.response?.statusCode == 401) {
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        // TODO(healthdastaan): In the auth milestone, call POST /v1/auth/refresh with refreshToken,
        // persist new tokens via tokenStorage.saveTokens(), and retry err.requestOptions.
      }
    }
    handler.next(err);
  }
}
