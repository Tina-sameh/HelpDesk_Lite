import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/utils/responsive.dart';
import '../providers/tickets_provider.dart';
import '../widgets/tickets_list_view.dart';

class AssignedTicketsPage extends StatefulWidget {
  const AssignedTicketsPage({super.key});

  @override
  State<AssignedTicketsPage> createState() => _AssignedTicketsPageState();
}

class _AssignedTicketsPageState extends State<AssignedTicketsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketsProvider>().loadAssignedTickets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ticketsProvider = context.watch<TicketsProvider>();

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Assigned Tickets',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          TicketsListView(
            tickets: ticketsProvider.assignedTickets,
            isLoading: ticketsProvider.isLoadingAssignedTickets,
            errorMessage: ticketsProvider.errorMessage,
            onRetry: () => ticketsProvider.loadAssignedTickets(),
            onRowTap: (ticket) => context.push(RoutePaths.ticketDetail(ticket.id)),
            showCreatedBy: true,
            emptyTitle: 'No assigned tickets',
            emptyMessage: 'Tickets assigned to you will appear here.',
            emptyIcon: Icons.assignment_outlined,
          ),
        ],
      ),
    );
  }
}
