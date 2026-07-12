import '../../../../core/enums/ticket_status.dart';
import '../../../tickets/domain/repositories/ticket_repository.dart';
import '../models/dashboard_stats_model.dart';
import 'dashboard_remote_data_source.dart';

/// Computes dashboard stats from the existing [TicketRepository] instead of
/// maintaining a second, separate set of mock ticket data.
class DashboardMockRemoteDataSource implements DashboardRemoteDataSource {
  DashboardMockRemoteDataSource({required TicketRepository ticketRepository})
      : _ticketRepository = ticketRepository;

  final TicketRepository _ticketRepository;

  @override
  Future<DashboardStatsModel> getDashboardStats() async {
    final tickets = await _ticketRepository.getAllTickets();

    var openCount = 0;
    var inProgressCount = 0;
    var resolvedCount = 0;
    var delayedCount = 0;

    for (final ticket in tickets) {
      switch (ticket.status) {
        case TicketStatus.open:
          openCount++;
        case TicketStatus.inProgress:
          inProgressCount++;
        case TicketStatus.resolved:
          resolvedCount++;
        case TicketStatus.delayed:
          delayedCount++;
      }
    }

    return DashboardStatsModel(
      openCount: openCount,
      inProgressCount: inProgressCount,
      resolvedCount: resolvedCount,
      delayedCount: delayedCount,
    );
  }
}
