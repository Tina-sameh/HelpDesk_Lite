import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> login({
    required String email,
    required String password,
  });

  Future<User?> restoreSession();

  Future<void> logout();

  User? get cachedUser;

  bool get hasValidSession;
}
