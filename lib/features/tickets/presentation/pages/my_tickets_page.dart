import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/utils/responsive.dart';
import '../providers/tickets_provider.dart';
import '../widgets/tickets_list_view.dart';

class MyTicketsPage extends StatefulWidget {
  const MyTicketsPage({super.key});

  @override
  State<MyTicketsPage> createState() => _MyTicketsPageState();
}

class _MyTicketsPageState extends State<MyTicketsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketsProvider>().loadMyTickets();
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Tickets',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              FilledButton.icon(
                onPressed: () => context.go(RoutePaths.createTicket),
                icon: const Icon(Icons.add),
                label: const Text('New Ticket'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TicketsListView(
            tickets: ticketsProvider.myTickets,
            isLoading: ticketsProvider.isLoadingMyTickets,
            errorMessage: ticketsProvider.errorMessage,
            onRetry: () => ticketsProvider.loadMyTickets(),
            onRowTap: (ticket) => context.push(RoutePaths.ticketDetail(ticket.id)),
            emptyTitle: 'No tickets yet',
            emptyMessage: 'Your submitted support tickets will appear here.',
            emptyIcon: Icons.confirmation_number_outlined,
            emptyActionLabel: 'Create Ticket',
            onEmptyAction: () => context.go(RoutePaths.createTicket),
          ),
        ],
      ),
    );
  }
}
