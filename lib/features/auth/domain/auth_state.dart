import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// Stub representing authentication states in the application.
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  const Authenticated(this.user);
  final UserEntity user;
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}
