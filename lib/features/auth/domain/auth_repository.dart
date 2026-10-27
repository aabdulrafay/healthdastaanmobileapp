import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// Domain contract for clinical authentication operations.
abstract class AuthRepository {
  /// Retrieves currently active user session from local storage or fresh /auth/me call.
  Future<UserEntity?> getCurrentUser();

  /// Authenticates using identifier (Email or Phone number) and password.
  Future<UserEntity> login({
    required String identifier,
    required String password,
    String? fcmToken,
  });

  /// Registers a new patient account and returns the generated userId for OTP verification.
  Future<String> registerPatient({
    required String password,
    required String givenName,
    required String familyName,
    String? email,
    String? phone,
    String? cnic,
    String? dob,
    String? gender,
  });

  /// Verifies a 6-digit OTP code sent for account activation or password reset.
  Future<void> verifyOtp({
    required String userId,
    required String code,
    String purpose = 'verify_account',
  });

  /// Resends a 6-digit OTP code.
  Future<void> resendOtp({
    required String userId,
    String? identifier,
  });

  /// Fetches the fresh user profile from GET /v1/auth/me.
  Future<UserEntity> getProfile();

  /// Revokes refresh token on backend and clears local secure storage.
  Future<void> logout();
}
