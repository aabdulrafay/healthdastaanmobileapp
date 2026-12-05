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
    String? identifier,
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

  static final _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  @override
  Future<String> registerPatient(RegisterPatientRequest request) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/register/patient',
        data: request.toJson(),
      );

      final body = response.data;
      final payloadData = (body?['data'] is Map<String, dynamic>)
          ? body!['data'] as Map<String, dynamic>
          : body;
      final userObj = payloadData?['user'] is Map<String, dynamic>
          ? payloadData!['user'] as Map<String, dynamic>
          : null;

      final userId = (payloadData?['userId'] ??
              payloadData?['id'] ??
              userObj?['id'] ??
              body?['userId'] ??
              body?['id'])
          ?.toString();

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

      final body = response.data;
      final payloadData = (body?['data'] is Map<String, dynamic>)
          ? body!['data'] as Map<String, dynamic>
          : body;
      final userObj = payloadData?['user'] is Map<String, dynamic>
          ? payloadData!['user'] as Map<String, dynamic>
          : null;

      final userId = (payloadData?['userId'] ??
              payloadData?['id'] ??
              userObj?['id'] ??
              body?['userId'] ??
              body?['id'])
          ?.toString();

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
      final trimmed = userId.trim();
      final isUuid = _uuidRegex.hasMatch(trimmed);
      await dio.post<Map<String, dynamic>>(
        '/auth/verify-otp',
        data: {
          if (isUuid) 'userId': trimmed else 'identifier': trimmed,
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
      final targetIdentifier = (identifier != null && identifier.trim().isNotEmpty)
          ? identifier.trim()
          : userId.trim();
      await dio.post<Map<String, dynamic>>(
        '/auth/resend-otp',
        data: {
          if (_uuidRegex.hasMatch(userId.trim())) 'userId': userId.trim(),
          if (targetIdentifier.isNotEmpty) 'identifier': targetIdentifier,
          'purpose': 'verify_account',
        },
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<String> forgotPassword({
    required String identifier,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/forgot-password',
        data: {
          'identifier': identifier.trim(),
        },
      );
      final body = response.data;
      final payloadData = (body?['data'] is Map<String, dynamic>)
          ? body!['data'] as Map<String, dynamic>
          : body;

      final userId = (payloadData?['userId'] ??
              payloadData?['id'] ??
              body?['userId'] ??
              body?['id'])
          ?.toString();
      return userId ?? '';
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
    String? identifier,
  }) async {
    try {
      final trimmedUserId = userId.trim();
      final payload = <String, dynamic>{
        if (_uuidRegex.hasMatch(trimmedUserId)) 'userId': trimmedUserId,
        if (identifier != null && identifier.trim().isNotEmpty)
          'identifier': identifier.trim(),
        'code': code.trim(),
        'newPassword': newPassword,
      };
      await dio.post<Map<String, dynamic>>(
        '/auth/reset-password',
        data: payload,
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
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'identifier': identifier.trim(),
          'password': password,
          'platform': platform ?? _resolvePlatform(),
          if (deviceToken != null && deviceToken.trim().isNotEmpty)
            'deviceToken': deviceToken.trim(),
        },
      );
      final body = response.data ?? {};
      final payloadData = (body['data'] is Map<String, dynamic>)
          ? body['data'] as Map<String, dynamic>
          : body;

      return AuthResponseDto.fromJson(payloadData);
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
      final body = response.data ?? {};
      final payloadData = (body['data'] is Map<String, dynamic>)
          ? body['data'] as Map<String, dynamic>
          : body;

      return UserEntity.fromJson(payloadData);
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
        data: {
          'refreshToken': refreshToken,
        },
      );
    } on DioException catch (_) {
      // Best-effort logout attempt
    }
  }
}

/// Provider for [AuthRemoteDataSource].
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRemoteDataSourceImpl(dio: dio);
});
