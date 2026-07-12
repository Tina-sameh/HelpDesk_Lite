import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/network/dio_client.dart';
import 'data/datasources/auth_local_data_source.dart';
import 'data/datasources/auth_mock_remote_data_source.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/auth_remote_data_source_impl.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/login_usecase.dart';
import 'domain/usecases/logout_usecase.dart';
import 'domain/usecases/restore_session_usecase.dart';
import 'presentation/providers/auth_provider.dart';

class AuthInjection {
  AuthInjection._();

  static AuthProvider createProvider({
    required SharedPreferences prefs,
    required DioClient dioClient,
  }) {
    final repository = createRepository(prefs: prefs, dioClient: dioClient);

    return AuthProvider(
      repository: repository,
      loginUseCase: LoginUseCase(repository),
      logoutUseCase: LogoutUseCase(repository),
      restoreSessionUseCase: RestoreSessionUseCase(repository),
    );
  }

  static AuthRepository createRepository({
    required SharedPreferences prefs,
    required DioClient dioClient,
  }) {
    final AuthRemoteDataSource remoteDataSource = AppConstants.useMockApi
        ? AuthMockRemoteDataSource()
        : AuthRemoteDataSourceImpl(dioClient);

    return AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: AuthLocalDataSourceImpl(prefs),
    );
  }
}
