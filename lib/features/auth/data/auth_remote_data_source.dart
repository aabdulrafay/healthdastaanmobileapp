import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/features/auth/data/models/auth_response_dto.dart';
import 'package:healthdastaan/features/auth/data/models/register_patient_request.dart';
import 'package:healthdastaan/features/auth/data/models/register_practitioner_request.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// Contract for making remote HTTP calls to NestJS auth endpoints.
abstract class AuthRemoteDataSource {
  Future<String> registerPatient(RegisterPatientRequest request);
  Future<String> registerPractitioner(RegisterPractitionerRequest request);
  Future<void> verifyOtp({
    required String userId,
    required String code,
    String purpose = 'verify_account',
  });
  Future<void> resendOtp({
    required String userId,
    String? identifier,
  });
  Future<String> forgotPassword({
    required String identifier,
  });
  Future<void> resetPassword({
    required String userId,
    required String code,
    required String newPassword,
  });
  Future<AuthResponseDto> login({
    required String identifier,
    required String password,
    String? platform,
    String? deviceToken,
  });
  Future<UserEntity> getProfile();
  Future<void> logout({required String refreshToken});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required this.dio});

  final Dio dio;

  static String _resolvePlatform() {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return 'android';
    }
  }

  @override
  Future<String> registerPatient(RegisterPatientRequest request) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/register/patient',
        data: request.toJson(),
      );
      final data = response.data;
      final userId = (data?['userId'] ?? data?['id'])?.toString();
      if (userId == null || userId.isEmpty) {
        throw const ApiException(
          message: 'Registration completed but user ID was not returned by server.',
        );
      }
      return userId;
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<String> registerPractitioner(RegisterPractitionerRequest request) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/register/practitioner',
        data: request.toJson(),
      );
      final data = response.data;
      final userId = (data?['userId'] ?? data?['id'])?.toString();
      if (userId == null || userId.isEmpty) {
        throw const ApiException(
          message: 'Practitioner registration completed but user ID was not returned by server.',
        );
      }
      return userId;
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<void> verifyOtp({
    required String userId,
    required String code,
    String purpose = 'verify_account',
  }) async {
    try {
      await dio.post<Map<String, dynamic>>(
        '/auth/verify-otp',
        data: {
          'userId': userId,
          'code': code.trim(),
          'purpose': purpose,
        },
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<void> resendOtp({
    required String userId,
    String? identifier,
  }) async {
    try {
      if (identifier != null && identifier.trim().isNotEmpty) {
        await dio.post<Map<String, dynamic>>(
          '/auth/forgot-password',
          data: {'identifier': identifier.trim()},
        );
        return;
      }
      await dio.post<Map<String, dynamic>>(
        '/auth/resend-otp',
        data: {'userId': userId},
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 && identifier != null && identifier.isNotEmpty) {
        await dio.post<Map<String, dynamic>>(
          '/auth/forgot-password',
          data: {'identifier': identifier.trim()},
        );
        return;
      }
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<String> forgotPassword({required String identifier}) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/forgot-password',
        data: {'identifier': identifier.trim()},
      );
      final message = response.data?['message']?.toString() ??
          'Password reset instructions sent.';
      return message;
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<void> resetPassword({
    required String userId,
    required String code,
    required String newPassword,
  }) async {
    try {
      await dio.post<Map<String, dynamic>>(
        '/auth/reset-password',
        data: {
          'userId': userId,
          'code': code.trim(),
          'newPassword': newPassword,
        },
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<AuthResponseDto> login({
    required String identifier,
    required String password,
    String? platform,
    String? deviceToken,
  }) async {
    final effectivePlatform = platform ?? _resolvePlatform();
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'identifier': identifier.trim(),
          'password': password,
          'platform': effectivePlatform,
          if (deviceToken != null && deviceToken.isNotEmpty) 'deviceToken': deviceToken,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException(message: 'Authentication server returned an empty response.');
      }
      return AuthResponseDto.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<UserEntity> getProfile() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/auth/me');
      final data = response.data;
      if (data == null) {
        throw const ApiException(message: 'Profile data could not be retrieved.');
      }
      return UserEntity.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    try {
      await dio.post<Map<String, dynamic>>(
        '/auth/logout',
        data: {'refreshToken': refreshToken},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }
}

/// Provider for [AuthRemoteDataSource].
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRemoteDataSourceImpl(dio: dio);
});
