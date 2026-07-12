import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/tickets/presentation/pages/assigned_tickets_page.dart';
import '../../features/tickets/presentation/pages/create_ticket_page.dart';
import '../../features/tickets/presentation/pages/delayed_tickets_page.dart';
import '../../features/tickets/presentation/pages/my_tickets_page.dart';
import '../../features/tickets/presentation/pages/open_tickets_page.dart';
import '../../features/tickets/presentation/pages/ticket_detail_page.dart';
import '../../features/authentication/presentation/providers/auth_provider.dart';
import '../widgets/app_shell.dart';
import 'route_paths.dart';

class AppRouter {
  AppRouter._();

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: RoutePaths.login,
      refreshListenable: authProvider,
      redirect: (context, state) {
        if (authProvider.isInitializing) return null;

        final isAuthenticated = authProvider.isAuthenticated;
        final isLoggingIn = state.matchedLocation == RoutePaths.login;

        if (!isAuthenticated && !isLoggingIn) {
          return RoutePaths.login;
        }

        if (isAuthenticated && isLoggingIn) {
          return authProvider.defaultRoute;
        }

        if (isAuthenticated && !_hasAccess(authProvider, state.matchedLocation)) {
          return authProvider.defaultRoute;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: RoutePaths.login,
          builder: (context, state) => const LoginPage(),
        ),
        ShellRoute(
          builder: (context, state, child) {
            final auth = context.watch<AuthProvider>();
            return AppShell(
              navigationItems: auth.navigationItems,
              userName: auth.userName,
              onLogout: () async {
                await auth.logout();
                if (context.mounted) {
                  context.go(RoutePaths.login);
                }
              },
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: RoutePaths.dashboard,
              builder: (context, state) => const DashboardPage(),
            ),
            GoRoute(
              path: RoutePaths.myTickets,
              builder: (context, state) => const MyTicketsPage(),
            ),
            GoRoute(
              path: RoutePaths.createTicket,
              builder: (context, state) => const CreateTicketPage(),
            ),
            GoRoute(
              path: RoutePaths.assignedTickets,
              builder: (context, state) => const AssignedTicketsPage(),
            ),
            GoRoute(
              path: RoutePaths.openTickets,
              builder: (context, state) => const OpenTicketsPage(),
            ),
            GoRoute(
              path: RoutePaths.delayedTickets,
              builder: (context, state) => const DelayedTicketsPage(),
            ),
            GoRoute(
              path: RoutePaths.ticketDetailPattern,
              builder: (context, state) => TicketDetailPage(
                ticketId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64),
              const SizedBox(height: 16),
              Text(
                'Page not found',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(state.uri.path),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go(RoutePaths.login),
                child: const Text('Go to Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Whether the signed-in user's role is allowed to view [path].
  ///
  /// Ticket detail is a shared destination reachable from every ticket
  /// list page regardless of role, so it's allowed for any authenticated
  /// user. Every other route must appear in the user's own
  /// [AuthProvider.navigationItems].
  static bool _hasAccess(AuthProvider authProvider, String path) {
    if (path == RoutePaths.login) return true;

    const staticTicketPaths = {
      RoutePaths.myTickets,
      RoutePaths.createTicket,
      RoutePaths.assignedTickets,
      RoutePaths.openTickets,
      RoutePaths.delayedTickets,
    };
    final isTicketDetail = path.startsWith('/tickets/') && !staticTicketPaths.contains(path);
    if (isTicketDetail) return true;

    return authProvider.navigationItems.any((item) => path.startsWith(item.path));
  }
}
