import '../../../../core/network/api_exception.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  User? _cachedUser;

  @override
  User? get cachedUser => _cachedUser;

  @override
  bool get hasValidSession => _cachedUser != null;

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await _remoteDataSource.login(
      email: email,
      password: password,
    );

    await _localDataSource.saveSession(
      token: response.token,
      user: response.user,
    );

    _cachedUser = response.user.toEntity();
    return _cachedUser!;
  }

  @override
  Future<User?> restoreSession() async {
    final token = await _localDataSource.getToken();
    if (token == null || token.isEmpty) {
      _cachedUser = null;
      return null;
    }

    final localUser = await _localDataSource.getUser();
    if (localUser != null) {
      _cachedUser = localUser.toEntity();
      _refreshSessionInBackground();
      return _cachedUser;
    }

    try {
      final remoteUser = await _remoteDataSource.getCurrentUser();
      await _localDataSource.saveSession(token: token, user: remoteUser);
      _cachedUser = remoteUser.toEntity();
      return _cachedUser;
    } on UnauthorizedException {
      await _localDataSource.clearSession();
      _cachedUser = null;
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } on ApiException catch (e) {
      if (e is! NetworkException) rethrow;
    } finally {
      await _localDataSource.clearSession();
      _cachedUser = null;
    }
  }

  void _refreshSessionInBackground() {
    _remoteDataSource.getCurrentUser().then((remoteUser) async {
      final token = await _localDataSource.getToken();
      if (token != null) {
        await _localDataSource.saveSession(token: token, user: remoteUser);
        _cachedUser = remoteUser.toEntity();
      }
    }).catchError((Object _) {});
  }
}
