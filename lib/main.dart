import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/loading_widget.dart';
import 'features/authentication/auth_injection.dart';
import 'features/authentication/domain/usecases/login_usecase.dart';
import 'features/authentication/domain/usecases/logout_usecase.dart';
import 'features/authentication/domain/usecases/restore_session_usecase.dart';
import 'features/authentication/presentation/providers/auth_provider.dart';
import 'features/dashboard/dashboard_injection.dart';
import 'features/dashboard/presentation/providers/dashboard_provider.dart';
import 'features/tickets/presentation/providers/tickets_provider.dart';
import 'features/tickets/tickets_injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final dioClient = DioClient(prefs: prefs);
  await dioClient.initPrefs(prefs);

  // Built once here (rather than via AuthInjection.createProvider) so the
  // same AuthRepository instance can also be shared with TicketsInjection.
  final authRepository = AuthInjection.createRepository(
    prefs: prefs,
    dioClient: dioClient,
  );
  final authProvider = AuthProvider(
    repository: authRepository,
    loginUseCase: LoginUseCase(authRepository),
    logoutUseCase: LogoutUseCase(authRepository),
    restoreSessionUseCase: RestoreSessionUseCase(authRepository),
  );
  await authProvider.initialize();

  final ticketsRepository = TicketsInjection.createRepository(
    dioClient: dioClient,
    authRepository: authRepository,
  );
  final ticketsProvider = TicketsInjection.createProvider(
    repository: ticketsRepository,
  );

  // Dashboard reuses the same TicketRepository instance (rather than its
  // own mock ticket data) so stats always reflect the same tickets shown
  // on the ticket list pages.
  final dashboardRepository = DashboardInjection.createRepository(
    dioClient: dioClient,
    ticketRepository: ticketsRepository,
  );
  final dashboardProvider = DashboardInjection.createProvider(
    repository: dashboardRepository,
  );

  final router = AppRouter.createRouter(authProvider);

  runApp(
    HelpDeskLiteApp(
      authProvider: authProvider,
      ticketsProvider: ticketsProvider,
      dashboardProvider: dashboardProvider,
      dioClient: dioClient,
      router: router,
    ),
  );
}

class HelpDeskLiteApp extends StatelessWidget {
  const HelpDeskLiteApp({
    super.key,
    required this.authProvider,
    required this.ticketsProvider,
    required this.dashboardProvider,
    required this.dioClient,
    required this.router,
  });

  final AuthProvider authProvider;
  final TicketsProvider ticketsProvider;
  final DashboardProvider dashboardProvider;
  final DioClient dioClient;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<TicketsProvider>.value(value: ticketsProvider),
        ChangeNotifierProvider<DashboardProvider>.value(value: dashboardProvider),
        Provider<DioClient>.value(value: dioClient),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isInitializing) {
            return MaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              home: const Scaffold(
                body: LoadingWidget(message: 'Loading...'),
              ),
            );
          }

          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
