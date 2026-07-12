import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/dashboard_bar_chart.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Monitor ticket progress and team workload.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 24),
          _buildContent(context, dashboard),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, DashboardProvider dashboard) {
    if (dashboard.isLoading && dashboard.stats == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 48),
        child: LoadingWidget(message: 'Loading dashboard...'),
      );
    }

    if (dashboard.errorMessage != null && dashboard.stats == null) {
      return ErrorStateWidget(
        message: dashboard.errorMessage!,
        onRetry: () => dashboard.loadStats(),
      );
    }

    final stats = dashboard.stats ??
        const DashboardStats(
          openCount: 0,
          inProgressCount: 0,
          resolvedCount: 0,
          delayedCount: 0,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsRow(context, stats),
        const SizedBox(height: 32),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tickets by Status',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 20),
                  DashboardBarChart(
                    bars: [
                      DashboardBarData(
                        label: 'Open',
                        count: stats.openCount,
                        color: AppTheme.statusOpen,
                      ),
                      DashboardBarData(
                        label: 'In Progress',
                        count: stats.inProgressCount,
                        color: AppTheme.statusInProgress,
                      ),
                      DashboardBarData(
                        label: 'Resolved',
                        count: stats.resolvedCount,
                        color: AppTheme.statusResolved,
                      ),
                      DashboardBarData(
                        label: 'Delayed',
                        count: stats.delayedCount,
                        color: AppTheme.statusDelayed,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context, DashboardStats stats) {
    final cards = [
      _StatCardData('Open Tickets', '${stats.openCount}', Icons.inbox_outlined, AppTheme.statusOpen),
      _StatCardData('In Progress', '${stats.inProgressCount}', Icons.pending_outlined, AppTheme.statusInProgress),
      _StatCardData('Resolved', '${stats.resolvedCount}', Icons.check_circle_outline, AppTheme.statusResolved),
      _StatCardData('Delayed', '${stats.delayedCount}', Icons.schedule_outlined, AppTheme.statusDelayed),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = Responsive.value(
          context: context,
          mobile: 1,
          tablet: 2,
          desktop: 4,
        );

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: Responsive.isMobile(context) ? 2.5 : 2,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) => _StatCard(data: cards[index]),
        );
      },
    );
  }
}

class _StatCardData {
  const _StatCardData(this.label, this.value, this.icon, this.color);

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});

  final _StatCardData data;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: data.color),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: data.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(data.icon, color: data.color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        data.label,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.value,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
