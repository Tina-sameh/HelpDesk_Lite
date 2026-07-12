import 'package:flutter/material.dart';

import '../../../../core/enums/user_role.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/widgets/navigation_item.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/restore_session_usecase.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthRepository repository,
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required RestoreSessionUseCase restoreSessionUseCase,
  })  : _repository = repository,
        _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase,
        _restoreSessionUseCase = restoreSessionUseCase;

  final AuthRepository _repository;
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final RestoreSessionUseCase _restoreSessionUseCase;

  User? _user;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _user != null;
  User? get user => _user;
  UserRole? get role => _user?.role;
  String? get userName => _user?.name;

  List<NavigationItem> get navigationItems {
    switch (_user?.role) {
      case UserRole.employee:
        return const [
          NavigationItem(
            label: 'My Tickets',
            path: RoutePaths.myTickets,
            icon: Icons.confirmation_number_outlined,
            selectedIcon: Icons.confirmation_number,
          ),
          NavigationItem(
            label: 'Create Ticket',
            path: RoutePaths.createTicket,
            icon: Icons.add_circle_outline,
            selectedIcon: Icons.add_circle,
          ),
        ];
      case UserRole.agent:
        return const [
          NavigationItem(
            label: 'Assigned Tickets',
            path: RoutePaths.assignedTickets,
            icon: Icons.assignment_outlined,
            selectedIcon: Icons.assignment,
          ),
        ];
      case UserRole.manager:
        return const [
          NavigationItem(
            label: 'Dashboard',
            path: RoutePaths.dashboard,
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
          ),
          NavigationItem(
            label: 'Open Tickets',
            path: RoutePaths.openTickets,
            icon: Icons.inbox_outlined,
            selectedIcon: Icons.inbox,
          ),
          NavigationItem(
            label: 'Delayed Tickets',
            path: RoutePaths.delayedTickets,
            icon: Icons.schedule_outlined,
            selectedIcon: Icons.schedule,
          ),
        ];
      case null:
        return [];
    }
  }

  String get defaultRoute {
    switch (_user?.role) {
      case UserRole.employee:
        return RoutePaths.myTickets;
      case UserRole.agent:
        return RoutePaths.assignedTickets;
      case UserRole.manager:
        return RoutePaths.dashboard;
      case null:
        return RoutePaths.login;
    }
  }

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();

    try {
      _user = await _restoreSessionUseCase();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _loginUseCase(email: email, password: password);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _logoutUseCase();
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
