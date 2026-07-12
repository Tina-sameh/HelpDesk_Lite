class AppConstants {
  AppConstants._();

  static const String appName = 'HelpDesk Lite';

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );

  static const double desktopBreakpoint = 1200;
  static const double tabletBreakpoint = 768;

  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration snackBarDuration = Duration(seconds: 4);

  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String userRoleKey = 'user_role';
  static const String userNameKey = 'user_name';

  /// Set to false when connecting to a real backend:
  /// flutter run -d chrome --dart-define=USE_MOCK_API=false
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );
}
