import 'user_model.dart';

class LoginResponseModel {
  const LoginResponseModel({
    required this.token,
    required this.user,
  });

  final String token;
  final UserModel user;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return LoginResponseModel(
      token: data['token'] as String? ?? data['access_token'] as String? ?? '',
      user: UserModel.fromJson(
        data['user'] as Map<String, dynamic>? ?? data,
      ),
    );
  }
}
