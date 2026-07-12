import 'package:flutter/material.dart';

import '../utils/responsive.dart';

typedef ResponsiveRowBuilder<T> = Widget Function(BuildContext context, T item);

class ResponsiveDataColumn<T> {
  const ResponsiveDataColumn({
    required this.label,
    required this.cellBuilder,
    this.flex = 1,
    this.showOnMobile = true,
  });

  final String label;
  final Widget Function(T item) cellBuilder;
  final int flex;
  final bool showOnMobile;
}

class ResponsiveDataTable<T> extends StatelessWidget {
  const ResponsiveDataTable({
    super.key,
    required this.items,
    required this.columns,
    this.onRowTap,
    this.emptyWidget,
    this.isLoading = false,
    this.loadingWidget,
    this.rowAccentColorBuilder,
  });

  final List<T> items;
  final List<ResponsiveDataColumn<T>> columns;
  final void Function(T item)? onRowTap;
  final Widget? emptyWidget;
  final bool isLoading;
  final Widget? loadingWidget;

  /// Optional accent color per row (e.g. ticket priority), rendered as a
  /// thin colored bar on the leading edge of each row/card.
  final Color? Function(T item)? rowAccentColorBuilder;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return loadingWidget ?? const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return emptyWidget ?? const SizedBox.shrink();
    }

    if (Responsive.isDesktop(context)) {
      return _DesktopTable<T>(
        items: items,
        columns: columns,
        onRowTap: onRowTap,
        rowAccentColorBuilder: rowAccentColorBuilder,
      );
    }

    return _MobileCardList<T>(
      items: items,
      columns: columns,
      onRowTap: onRowTap,
      rowAccentColorBuilder: rowAccentColorBuilder,
    );
  }
}

class _DesktopTable<T> extends StatelessWidget {
  const _DesktopTable({
    required this.items,
    required this.columns,
    this.onRowTap,
    this.rowAccentColorBuilder,
  });

  final List<T> items;
  final List<ResponsiveDataColumn<T>> columns;
  final void Function(T item)? onRowTap;
  final Color? Function(T item)? rowAccentColorBuilder;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasAccent = rowAccentColorBuilder != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.sizeOf(context).width - 64,
          ),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            ),
            columns: [
              if (hasAccent) const DataColumn(label: SizedBox(width: 4)),
              ...columns.map((col) => DataColumn(label: Text(col.label))),
            ],
            rows: items.map((item) {
              final accent = rowAccentColorBuilder?.call(item);

              return DataRow(
                onSelectChanged: onRowTap != null ? (_) => onRowTap!(item) : null,
                cells: [
                  if (hasAccent)
                    DataCell(
                      Container(
                        width: 4,
                        height: 28,
                        decoration: BoxDecoration(
                          color: accent ?? Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ...columns.map((col) => DataCell(col.cellBuilder(item))),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _MobileCardList<T> extends StatelessWidget {
  const _MobileCardList({
    required this.items,
    required this.columns,
    this.onRowTap,
    this.rowAccentColorBuilder,
  });

  final List<T> items;
  final List<ResponsiveDataColumn<T>> columns;
  final void Function(T item)? onRowTap;
  final Color? Function(T item)? rowAccentColorBuilder;

  @override
  Widget build(BuildContext context) {
    final visibleColumns = columns.where((c) => c.showOnMobile).toList();

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        final accent = rowAccentColorBuilder?.call(item);

        final content = InkWell(
          onTap: onRowTap != null ? () => onRowTap!(item) : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < visibleColumns.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 100,
                        child: Text(
                          visibleColumns[i].label,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                      Expanded(child: visibleColumns[i].cellBuilder(item)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );

        return Card(
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (accent != null) Container(width: 4, color: accent),
                Expanded(child: content),
              ],
            ),
          ),
        );
      },
    );
  }
}
