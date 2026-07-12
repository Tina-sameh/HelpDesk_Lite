import '../../../../core/enums/ticket_priority.dart';
import '../../../../core/enums/ticket_status.dart';
import '../entities/ticket.dart';

abstract class TicketRepository {
  Future<List<Ticket>> getMyTickets();

  Future<List<Ticket>> getAssignedTickets();

  Future<List<Ticket>> getOpenTickets();

  Future<List<Ticket>> getDelayedTickets();

  Future<List<Ticket>> getAllTickets();

  Future<Ticket> getTicketById(String id);

  Future<Ticket> createTicket({
    required String title,
    required String description,
    required TicketPriority priority,
  });

  Future<Ticket> updateTicketStatus({
    required String id,
    required TicketStatus status,
  });
}
