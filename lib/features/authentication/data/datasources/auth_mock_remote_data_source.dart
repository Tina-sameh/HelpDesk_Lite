import '../../../../core/enums/user_role.dart';
import '../../../../core/network/api_exception.dart';
import '../models/login_response_model.dart';
import '../models/user_model.dart';
import 'auth_remote_data_source.dart';

/// Mock auth for local development without a backend.
///
/// Test accounts (password for all: `password123`):
/// - employee@helpdesk.com
/// - agent@helpdesk.com
/// - manager@helpdesk.com
class AuthMockRemoteDataSource implements AuthRemoteDataSource {
  static const String mockPassword = 'password123';

  static const Map<String, _MockAccount> _accounts = {
    'employee@helpdesk.com': _MockAccount(
      id: 'emp-001',
      name: 'John Employee',
      role: UserRole.employee,
    ),
    'agent@helpdesk.com': _MockAccount(
      id: 'agent-001',
      name: 'Sarah Agent',
      role: UserRole.agent,
    ),
    'manager@helpdesk.com': _MockAccount(
      id: 'mgr-001',
      name: 'Mike Manager',
      role: UserRole.manager,
    ),
  };

  String? _activeEmail;

  @override
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final normalizedEmail = email.trim().toLowerCase();
    final account = _accounts[normalizedEmail];

    if (account == null || password != mockPassword) {
      throw const ApiException(
        message: 'Invalid email or password.',
        statusCode: 401,
      );
    }

    _activeEmail = normalizedEmail;

    return LoginResponseModel(
      token: 'mock_jwt_token_${account.id}',
      user: UserModel(
        id: account.id,
        email: normalizedEmail,
        name: account.name,
        role: account.role,
      ),
    );
  }

  @override
  Future<UserModel> getCurrentUser() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (_activeEmail == null) {
      throw const UnauthorizedException();
    }

    final account = _accounts[_activeEmail!]!;
    return UserModel(
      id: account.id,
      email: _activeEmail!,
      name: account.name,
      role: account.role,
    );
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _activeEmail = null;
  }
}

class _MockAccount {
  const _MockAccount({
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final UserRole role;
}
