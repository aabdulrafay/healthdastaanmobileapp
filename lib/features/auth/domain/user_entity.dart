/// Stub domain entity representing an authenticated user.
class UserEntity {
  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    this.phoneNumber,
  });

  final String id;
  final String email;
  final String fullName;
  final String? phoneNumber;
}
