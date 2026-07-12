import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<String?> getToken();
  Future<UserModel?> getUser();
  Future<void> saveSession({required String token, required UserModel user});
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> getToken() async {
    return _prefs.getString(AppConstants.authTokenKey);
  }

  @override
  Future<UserModel?> getUser() async {
    return UserModel.fromJsonString(_prefs.getString(AppConstants.userDataKey));
  }

  @override
  Future<void> saveSession({
    required String token,
    required UserModel user,
  }) async {
    await _prefs.setString(AppConstants.authTokenKey, token);
    await _prefs.setString(AppConstants.userDataKey, user.toJsonString());
  }

  @override
  Future<void> clearSession() async {
    await _prefs.remove(AppConstants.authTokenKey);
    await _prefs.remove(AppConstants.userDataKey);
    await _prefs.remove(AppConstants.userRoleKey);
    await _prefs.remove(AppConstants.userNameKey);
  }
}
