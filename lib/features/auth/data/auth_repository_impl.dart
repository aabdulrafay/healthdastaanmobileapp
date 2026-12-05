import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/auth/data/auth_remote_data_source.dart';
import 'package:healthdastaan/features/auth/data/models/register_patient_request.dart';
import 'package:healthdastaan/features/auth/data/models/register_practitioner_request.dart';
import 'package:healthdastaan/features/auth/domain/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// Concrete implementation of [AuthRepository] coordinating network calls,
/// secure token storage, and persistent user session caching.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
  });

  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  @override
  Future<UserEntity?> getCurrentUser() async {
    final accessToken = await tokenStorage.getAccessToken();
    final refreshToken = await tokenStorage.getRefreshToken();

    if (accessToken == null || refreshToken == null) {
      return null;
    }

    // Read cached user session first for responsive startup / offline support
    UserEntity? cachedUser;
    final cachedSession = await tokenStorage.getUserSession();
    if (cachedSession != null && cachedSession.isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedSession);
        if (decoded is Map<String, dynamic>) {
          cachedUser = UserEntity.fromJson(decoded);
        }
      } on Object catch (_) {}
    }

    // Try verifying and updating with live profile from backend
    try {
      final freshProfile = await remoteDataSource.getProfile();
      await tokenStorage.saveUserSession(jsonEncode(freshProfile.toJson()));
      return freshProfile;
    } on Object catch (_) {
      // Fallback to cached user if offline or server temporarily unavailable
      return cachedUser;
    }
  }

  @override
  Future<UserEntity> login({
    required String identifier,
    required String password,
    String? fcmToken,
  }) async {
    final response = await remoteDataSource.login(
      identifier: identifier,
      password: password,
      deviceToken: fcmToken,
    );

    await tokenStorage.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    await tokenStorage.saveUserSession(jsonEncode(response.user.toJson()));

    return response.user;
  }

  @override
  Future<String> registerPatient({
    required String password,
    required String givenName,
    required String familyName,
    String nationalityCode = 'PK',
    String? email,
    String? phone,
    String? cnic,
    String? dob,
    String? gender,
    bool acceptedTerms = true,
  }) async {
    final request = RegisterPatientRequest(
      password: password,
      givenName: givenName,
      familyName: familyName,
      nationalityCode: nationalityCode,
      email: email,
      phone: phone,
      cnic: cnic,
      dob: dob,
      gender: gender,
      acceptedTerms: acceptedTerms,
    );
    return remoteDataSource.registerPatient(request);
  }

  @override
  Future<String> registerPractitioner({
    required String password,
    required String registrationNumber,
    required String category,
    required String givenName,
    required String familyName,
    String nationalityCode = 'PK',
    String registrationCountry = 'PK',
    String registrationAuthority = 'PMDC',
    String? qualification,
    String? bio,
    String? email,
    String? phone,
    String? cnic,
    String? gender,
    bool acceptedTerms = true,
  }) async {
    final request = RegisterPractitionerRequest(
      password: password,
      registrationNumber: registrationNumber,
      category: category,
      givenName: givenName,
      familyName: familyName,
      nationalityCode: nationalityCode,
      registrationCountry: registrationCountry,
      registrationAuthority: registrationAuthority,
      qualification: qualification,
      bio: bio,
      email: email,
      phone: phone,
      cnic: cnic,
      gender: gender,
      acceptedTerms: acceptedTerms,
    );
    return remoteDataSource.registerPractitioner(request);
  }

  @override
  Future<void> verifyOtp({
    required String userId,
    required String code,
    String purpose = 'verify_account',
  }) {
    return remoteDataSource.verifyOtp(
      userId: userId,
      code: code,
      purpose: purpose,
    );
  }

  @override
  Future<void> resendOtp({
    required String userId,
    String? identifier,
  }) {
    return remoteDataSource.resendOtp(
      userId: userId,
      identifier: identifier,
    );
  }

  @override
  Future<String> forgotPassword({required String identifier}) {
    return remoteDataSource.forgotPassword(identifier: identifier);
  }

  @override
  Future<void> resetPassword({
    required String userId,
    required String code,
    required String newPassword,
    String? identifier,
  }) {
    return remoteDataSource.resetPassword(
      userId: userId,
      code: code,
      newPassword: newPassword,
      identifier: identifier,
    );
  }

  @override
  Future<UserEntity> getProfile() async {
    final profile = await remoteDataSource.getProfile();
    await tokenStorage.saveUserSession(jsonEncode(profile.toJson()));
    return profile;
  }

  @override
  Future<void> logout() async {
    try {
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await remoteDataSource.logout(refreshToken: refreshToken);
      }
    } on Object catch (_) {
      // Ignore network errors during logout so local session is always wiped
    } finally {
      await tokenStorage.clearTokens();
      await tokenStorage.clearUserSession();
    }
  }
}

/// Provider for [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthRepositoryImpl(
    remoteDataSource: remoteDataSource,
    tokenStorage: tokenStorage,
  );
});
