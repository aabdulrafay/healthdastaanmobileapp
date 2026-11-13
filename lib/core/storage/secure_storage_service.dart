import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstract interface for secure key-value storage so it can be easily mocked in tests.
abstract class SecureStorage {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<void> deleteAll();
  Future<bool> containsKey({required String key});
}

/// Concrete implementation wrapping [FlutterSecureStorage] with in-memory fallback
/// for web and platforms where hardware keystore may be restricted.
class FlutterSecureStorageService implements SecureStorage {
  FlutterSecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = {};

  @override
  Future<void> write({required String key, required String value}) async {
    try {
      await _storage.write(key: key, value: value);
    } on Object catch (_) {
      _memoryFallback[key] = value;
    }
  }

  @override
  Future<String?> read({required String key}) async {
    try {
      final val = await _storage.read(key: key);
      return val ?? _memoryFallback[key];
    } on Object catch (_) {
      return _memoryFallback[key];
    }
  }

  @override
  Future<void> delete({required String key}) async {
    try {
      await _storage.delete(key: key);
    } on Object catch (_) {}
    _memoryFallback.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } on Object catch (_) {}
    _memoryFallback.clear();
  }

  @override
  Future<bool> containsKey({required String key}) async {
    try {
      final exists = await _storage.containsKey(key: key);
      return exists || _memoryFallback.containsKey(key);
    } on Object catch (_) {
      return _memoryFallback.containsKey(key);
    }
  }
}

/// Helper for storing authentication tokens in secure storage.
class TokenStorage {
  const TokenStorage(this._storage);

  final SecureStorage _storage;

  static const String _accessTokenKey = 'hd_access_token';
  static const String _refreshTokenKey = 'hd_refresh_token';
  static const String _userSessionKey = 'hd_user_session';
  static const String _onboardingCompletedKey = 'hd_onboarding_completed';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<void> saveUserSession(String userJson) =>
      _storage.write(key: _userSessionKey, value: userJson);

  Future<String?> getUserSession() => _storage.read(key: _userSessionKey);

  Future<void> clearUserSession() => _storage.delete(key: _userSessionKey);

  Future<bool> isOnboardingCompleted() async {
    final val = await _storage.read(key: _onboardingCompletedKey);
    return val == 'true';
  }

  Future<void> setOnboardingCompleted() =>
      _storage.write(key: _onboardingCompletedKey, value: 'true');

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  Future<void> clearAll() async {
    await clearTokens();
    await clearUserSession();
  }
}

/// Provider for the secure storage interface.
final secureStorageProvider = Provider<SecureStorage>((ref) {
  return FlutterSecureStorageService();
});

/// Provider for token storage.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return TokenStorage(storage);
});
