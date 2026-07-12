import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/login_response_model.dart';
import '../models/user_model.dart';
import 'auth_remote_data_source.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Invalid response from server.');
    }

    final loginResponse = LoginResponseModel.fromJson(data);
    if (loginResponse.token.isEmpty) {
      throw const ApiException(message: 'Authentication token was not returned.');
    }

    return loginResponse;
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await _dioClient.get<Map<String, dynamic>>(ApiEndpoints.me);
    final data = response.data;

    if (data == null) {
      throw const ApiException(message: 'Invalid response from server.');
    }

    final userJson = data['user'] as Map<String, dynamic>? ?? data;
    return UserModel.fromJson(userJson);
  }

  @override
  Future<void> logout() async {
    try {
      await _dioClient.post<void>(ApiEndpoints.logout);
    } on ApiException catch (e) {
      if (e is! NetworkException) rethrow;
    }
  }
}
