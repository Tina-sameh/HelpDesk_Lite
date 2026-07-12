import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/utils/responsive.dart';
import '../providers/tickets_provider.dart';
import '../widgets/tickets_list_view.dart';

class OpenTicketsPage extends StatefulWidget {
  const OpenTicketsPage({super.key});

  @override
  State<OpenTicketsPage> createState() => _OpenTicketsPageState();
}

class _OpenTicketsPageState extends State<OpenTicketsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketsProvider>().loadOpenTickets();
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
            'Open Tickets',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          TicketsListView(
            tickets: ticketsProvider.openTickets,
            isLoading: ticketsProvider.isLoadingOpenTickets,
            errorMessage: ticketsProvider.errorMessage,
            onRetry: () => ticketsProvider.loadOpenTickets(),
            onRowTap: (ticket) => context.push(RoutePaths.ticketDetail(ticket.id)),
            showCreatedBy: true,
            emptyTitle: 'No open tickets',
            emptyMessage: 'All caught up. New tickets will show up here.',
            emptyIcon: Icons.inbox_outlined,
          ),
        ],
      ),
    );
  }
}
