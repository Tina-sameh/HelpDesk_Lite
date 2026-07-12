import '../../domain/entities/dashboard_stats.dart';

class DashboardStatsModel {
  const DashboardStatsModel({
    required this.openCount,
    required this.inProgressCount,
    required this.resolvedCount,
    required this.delayedCount,
  });

  final int openCount;
  final int inProgressCount;
  final int resolvedCount;
  final int delayedCount;

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      openCount: (json['open_count'] ?? json['openCount'] ?? 0) as int,
      inProgressCount: (json['in_progress_count'] ?? json['inProgressCount'] ?? 0) as int,
      resolvedCount: (json['resolved_count'] ?? json['resolvedCount'] ?? 0) as int,
      delayedCount: (json['delayed_count'] ?? json['delayedCount'] ?? 0) as int,
    );
  }

  DashboardStats toEntity() {
    return DashboardStats(
      openCount: openCount,
      inProgressCount: inProgressCount,
      resolvedCount: resolvedCount,
      delayedCount: delayedCount,
    );
  }
}
