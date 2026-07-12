import 'package:flutter/material.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/usecases/get_dashboard_stats_usecase.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider({required GetDashboardStatsUseCase getDashboardStatsUseCase})
      : _getDashboardStatsUseCase = getDashboardStatsUseCase;

  final GetDashboardStatsUseCase _getDashboardStatsUseCase;

  DashboardStats? _stats;
  bool _isLoading = false;
  String? _errorMessage;

  DashboardStats? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _stats = await _getDashboardStatsUseCase();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
