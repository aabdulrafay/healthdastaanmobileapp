import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// Stub contract for authentication operations.
abstract class AuthRepository {
  Future<UserEntity?> getCurrentUser();
  Future<void> login({required String email, required String password});
  Future<void> logout();
}

/// Stub implementation for initial setup phase.
class AuthRepositoryStub implements AuthRepository {
  @override
  Future<UserEntity?> getCurrentUser() async => null;

  @override
  Future<void> login({required String email, required String password}) async {
    // Stub only: full auth implementation in later sprint.
  }

  @override
  Future<void> logout() async {
    // Stub only.
  }
}

/// Provider for [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryStub();
});
