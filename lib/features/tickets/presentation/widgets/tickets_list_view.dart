import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/responsive_data_table.dart';
import '../../../../core/widgets/ticket_priority_badge.dart';
import '../../../../core/widgets/ticket_status_badge.dart';
import '../../domain/entities/ticket.dart';

/// Shared loading/error/empty/table view reused by every ticket list page
/// (My Tickets, Assigned Tickets, Open Tickets, Delayed Tickets).
class TicketsListView extends StatelessWidget {
  const TicketsListView({
    super.key,
    required this.tickets,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.emptyIcon,
    this.onRowTap,
    this.showCreatedBy = false,
    this.emptyActionLabel,
    this.onEmptyAction,
  });

  final List<Ticket> tickets;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;
  final void Function(Ticket ticket)? onRowTap;
  final bool showCreatedBy;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  @override
  Widget build(BuildContext context) {
    if (isLoading && tickets.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 48),
        child: LoadingWidget(message: 'Loading tickets...'),
      );
    }

    if (errorMessage != null && tickets.isEmpty) {
      return ErrorStateWidget(message: errorMessage!, onRetry: onRetry);
    }

    return ResponsiveDataTable<Ticket>(
      items: tickets,
      onRowTap: onRowTap,
      rowAccentColorBuilder: (ticket) => AppTheme.colorForPriorityValue(ticket.priority.value),
      columns: [
        ResponsiveDataColumn<Ticket>(
          label: 'ID',
          flex: 1,
          showOnMobile: false,
          cellBuilder: (ticket) => Text(
            ticket.id,
            style: const TextStyle(
              fontFamily: AppTheme.monospaceFontFamily,
              fontSize: 12,
              color: AppTheme.textSlate,
            ),
          ),
        ),
        ResponsiveDataColumn<Ticket>(
          label: 'Title',
          flex: 3,
          cellBuilder: (ticket) => Text(
            ticket.title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        if (showCreatedBy)
          ResponsiveDataColumn<Ticket>(
            label: 'Created By',
            flex: 2,
            cellBuilder: (ticket) => Text(
              ticket.createdByName,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ResponsiveDataColumn<Ticket>(
          label: 'Status',
          flex: 2,
          cellBuilder: (ticket) => TicketStatusBadge(status: ticket.status),
        ),
        ResponsiveDataColumn<Ticket>(
          label: 'Priority',
          flex: 2,
          cellBuilder: (ticket) => TicketPriorityBadge(priority: ticket.priority),
        ),
        ResponsiveDataColumn<Ticket>(
          label: 'Created',
          flex: 2,
          cellBuilder: (ticket) => Text(DateFormat('MMM d, yyyy').format(ticket.createdAt)),
        ),
      ],
      emptyWidget: EmptyStateWidget(
        title: emptyTitle,
        message: emptyMessage,
        icon: emptyIcon,
        actionLabel: emptyActionLabel,
        onAction: onEmptyAction,
      ),
    );
  }
}
