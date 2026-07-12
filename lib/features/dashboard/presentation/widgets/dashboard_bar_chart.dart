import 'package:flutter/material.dart';

class DashboardBarData {
  const DashboardBarData({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;
}

/// Simple horizontal bar chart built from plain Flutter widgets, avoiding
/// the need to add a charting package dependency for a handful of bars.
class DashboardBarChart extends StatelessWidget {
  const DashboardBarChart({super.key, required this.bars});

  final List<DashboardBarData> bars;

  @override
  Widget build(BuildContext context) {
    final maxCount = bars.fold<int>(0, (max, bar) => bar.count > max ? bar.count : max);
    final safeMax = maxCount == 0 ? 1 : maxCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final bar in bars)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(bar.label, style: Theme.of(context).textTheme.bodyMedium),
                    Text(
                      '${bar.count}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final filledWidth = constraints.maxWidth * (bar.count / safeMax);

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Stack(
                        children: [
                          Container(
                            height: 10,
                            width: constraints.maxWidth,
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            height: 10,
                            width: filledWidth,
                            color: bar.color,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}
