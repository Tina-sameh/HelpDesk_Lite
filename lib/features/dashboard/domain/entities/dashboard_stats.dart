class DashboardStats {
  const DashboardStats({
    required this.openCount,
    required this.inProgressCount,
    required this.resolvedCount,
    required this.delayedCount,
  });

  final int openCount;
  final int inProgressCount;
  final int resolvedCount;
  final int delayedCount;

  int get totalCount => openCount + inProgressCount + resolvedCount + delayedCount;
}
