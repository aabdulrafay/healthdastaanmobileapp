import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/auth/data/auth_remote_data_source.dart';
import 'package:healthdastaan/features/auth/data/auth_repository_impl.dart';
import 'package:healthdastaan/features/auth/data/models/auth_response_dto.dart';
import 'package:healthdastaan/features/auth/data/models/register_patient_request.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}
class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockTokenStorage mockTokenStorage;
  late AuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const RegisterPatientRequest(
        password: 'Password123!',
        givenName: 'Fatima',
        familyName: 'Khan',
      ),
    );
  });

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockTokenStorage = MockTokenStorage();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      tokenStorage: mockTokenStorage,
    );
  });

  const testUser = UserEntity(
    id: 'user_123',
    givenName: 'Fatima',
    familyName: 'Khan',
    email: 'fatima@example.com',
    phoneNumber: '+923001234567',
  );

  group('AuthRepository.login', () {
    test('authenticates, stores tokens and user session, returns user', () async {
      when(
        () => mockRemoteDataSource.login(
          identifier: 'fatima@example.com',
          password: 'Password123!',
          deviceToken: any(named: 'deviceToken'),
        ),
      ).thenAnswer(
        (_) async => const AuthResponseDto(
          accessToken: 'access_jwt_123',
          refreshToken: 'refresh_uuid_7d',
          user: testUser,
        ),
      );

      when(
        () => mockTokenStorage.saveTokens(
          accessToken: 'access_jwt_123',
          refreshToken: 'refresh_uuid_7d',
        ),
      ).thenAnswer((_) async {});

      when(() => mockTokenStorage.saveUserSession(any())).thenAnswer((_) async {});

      final user = await repository.login(
        identifier: 'fatima@example.com',
        password: 'Password123!',
      );

      expect(user.id, 'user_123');
      expect(user.fullName, 'Fatima Khan');
      verify(
        () => mockTokenStorage.saveTokens(
          accessToken: 'access_jwt_123',
          refreshToken: 'refresh_uuid_7d',
        ),
      ).called(1);
      verify(() => mockTokenStorage.saveUserSession(any())).called(1);
    });
  });

  group('AuthRepository.registerPatient', () {
    test('sends registration payload and returns userId', () async {
      when(() => mockRemoteDataSource.registerPatient(any()))
          .thenAnswer((_) async => 'generated_user_id_888');

      final userId = await repository.registerPatient(
        password: 'Password123!',
        givenName: 'Fatima',
        familyName: 'Khan',
        email: 'fatima@example.com',
      );

      expect(userId, 'generated_user_id_888');
      verify(() => mockRemoteDataSource.registerPatient(any())).called(1);
    });
  });

  group('AuthRepository.verifyOtp', () {
    test('delegates OTP verification to remote data source', () async {
      when(
        () => mockRemoteDataSource.verifyOtp(
          userId: 'user_123',
          code: '123456',
        ),
      ).thenAnswer((_) async {});

      await repository.verifyOtp(userId: 'user_123', code: '123456');

      verify(
        () => mockRemoteDataSource.verifyOtp(
          userId: 'user_123',
          code: '123456',
        ),
      ).called(1);
    });
  });

  group('AuthRepository.logout', () {
    test('calls backend logout and clears local secure storage', () async {
      when(() => mockTokenStorage.getRefreshToken())
          .thenAnswer((_) async => 'refresh_token_to_revoke');
      when(() => mockRemoteDataSource.logout(refreshToken: 'refresh_token_to_revoke'))
          .thenAnswer((_) async {});
      when(() => mockTokenStorage.clearTokens()).thenAnswer((_) async {});
      when(() => mockTokenStorage.clearUserSession()).thenAnswer((_) async {});

      await repository.logout();

      verify(
        () => mockRemoteDataSource.logout(refreshToken: 'refresh_token_to_revoke'),
      ).called(1);
      verify(() => mockTokenStorage.clearTokens()).called(1);
      verify(() => mockTokenStorage.clearUserSession()).called(1);
    });
  });
}
