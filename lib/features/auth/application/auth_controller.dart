import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/auth/data/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// Controller stub for managing authentication state.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const Unauthenticated();
  }

  Future<void> login(String email, String password) async {
    state = const AuthLoading();
    final repository = ref.read(authRepositoryProvider);
    await repository.login(email: email, password: password);
    state = const Unauthenticated();
  }

  Future<void> logout() async {
    final repository = ref.read(authRepositoryProvider);
    await repository.logout();
    state = const Unauthenticated();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);
