import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/utils/responsive.dart';
import '../providers/tickets_provider.dart';
import '../widgets/tickets_list_view.dart';

class DelayedTicketsPage extends StatefulWidget {
  const DelayedTicketsPage({super.key});

  @override
  State<DelayedTicketsPage> createState() => _DelayedTicketsPageState();
}

class _DelayedTicketsPageState extends State<DelayedTicketsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketsProvider>().loadDelayedTickets();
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
            'Delayed Tickets',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          TicketsListView(
            tickets: ticketsProvider.delayedTickets,
            isLoading: ticketsProvider.isLoadingDelayedTickets,
            errorMessage: ticketsProvider.errorMessage,
            onRetry: () => ticketsProvider.loadDelayedTickets(),
            onRowTap: (ticket) => context.push(RoutePaths.ticketDetail(ticket.id)),
            showCreatedBy: true,
            emptyTitle: 'No delayed tickets',
            emptyMessage: 'Tickets exceeding their SLA window will appear here.',
            emptyIcon: Icons.schedule_outlined,
          ),
        ],
      ),
    );
  }
}
