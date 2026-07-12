import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/enums/ticket_status.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/ticket_priority_badge.dart';
import '../../../../core/widgets/ticket_status_badge.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../domain/entities/ticket.dart';
import '../providers/tickets_provider.dart';

class TicketDetailPage extends StatefulWidget {
  const TicketDetailPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  bool _isLoading = true;
  Ticket? _ticket;
  String? _errorMessage;
  TicketStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTicket());
  }

  Future<void> _loadTicket() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final tickets = context.read<TicketsProvider>();
    final ticket = await tickets.getTicketById(widget.ticketId);

    if (!mounted) return;

    setState(() {
      _ticket = ticket;
      _selectedStatus = ticket?.status;
      _isLoading = false;
      _errorMessage = ticket == null ? tickets.errorMessage : null;
    });
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.myTickets);
    }
  }

  Future<void> _applyStatusUpdate(TicketStatus status) async {
    final tickets = context.read<TicketsProvider>();
    final updated = await tickets.updateTicketStatus(
      id: widget.ticketId,
      status: status,
    );

    if (!mounted) return;

    if (updated != null) {
      setState(() {
        _ticket = updated;
        _selectedStatus = updated.status;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ticket status updated to ${status.label}.')),
      );
    } else if (tickets.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tickets.errorMessage!)),
      );
    }
  }

  Future<void> _handleCloseTicket() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close ticket?'),
        content: const Text('This will mark the ticket as resolved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Close Ticket'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _applyStatusUpdate(TicketStatus.resolved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: _handleBack,
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Back',
              ),
              const SizedBox(width: 8),
              Text(
                'Ticket Details',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildContent(context),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 48),
        child: LoadingWidget(message: 'Loading ticket...'),
      );
    }

    if (_errorMessage != null) {
      return ErrorStateWidget(
        message: _errorMessage!,
        onRetry: _loadTicket,
      );
    }

    final ticket = _ticket;
    if (ticket == null) {
      return const EmptyStateWidget(
        title: 'Ticket not found',
        message: 'This ticket may have been removed or does not exist.',
        icon: Icons.search_off,
      );
    }

    final auth = context.watch<AuthProvider>();
    final tickets = context.watch<TicketsProvider>();
    final isAgent = auth.role == UserRole.agent;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 4,
              color: AppTheme.colorForPriorityValue(ticket.priority.value),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.id,
                    style: const TextStyle(
                      fontFamily: AppTheme.monospaceFontFamily,
                      fontSize: 13,
                      color: AppTheme.textSlate,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ticket.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      TicketStatusBadge(status: ticket.status),
                      TicketPriorityBadge(priority: ticket.priority),
                    ],
                  ),
                  const Divider(height: 32),
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ticket.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Divider(height: 32),
                  _buildInfoRow(
                    context,
                    icon: Icons.person_outline,
                    label: 'Created by',
                    value: ticket.createdByName,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    context,
                    icon: Icons.support_agent_outlined,
                    label: 'Assigned agent',
                    value: ticket.assignedToName ?? 'Unassigned',
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    context,
                    icon: Icons.calendar_today_outlined,
                    label: 'Created on',
                    value: DateFormat('MMM d, yyyy').format(ticket.createdAt),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    context,
                    icon: Icons.update_outlined,
                    label: 'Last updated',
                    value: DateFormat('MMM d, yyyy').format(ticket.updatedAt),
                  ),
                  if (isAgent) ...[
                    const Divider(height: 32),
                    Text(
                      'Agent Actions',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 220,
                          child: DropdownButtonFormField<TicketStatus>(
                            value: _selectedStatus,
                            decoration: const InputDecoration(
                              labelText: 'Update Status',
                              isDense: true,
                            ),
                            items: TicketStatus.values
                                .map(
                                  (status) => DropdownMenuItem(
                                    value: status,
                                    child: Text(status.label),
                                  ),
                                )
                                .toList(),
                            onChanged: tickets.isUpdatingStatus
                                ? null
                                : (status) {
                                    if (status != null) {
                                      setState(() => _selectedStatus = status);
                                      _applyStatusUpdate(status);
                                    }
                                  },
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: (tickets.isUpdatingStatus ||
                                  ticket.status == TicketStatus.resolved)
                              ? null
                              : _handleCloseTicket,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Close Ticket'),
                        ),
                        if (tickets.isUpdatingStatus)
                          const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
