import '../../../../core/enums/ticket_priority.dart';
import '../../../../core/enums/ticket_status.dart';
import '../models/ticket_model.dart';

abstract class TicketRemoteDataSource {
  Future<List<TicketModel>> getMyTickets();

  Future<List<TicketModel>> getAssignedTickets();

  Future<List<TicketModel>> getOpenTickets();

  Future<List<TicketModel>> getDelayedTickets();

  Future<List<TicketModel>> getAllTickets();

  Future<TicketModel> getTicketById(String id);

  Future<TicketModel> createTicket({
    required String title,
    required String description,
    required TicketPriority priority,
  });

  Future<TicketModel> updateTicketStatus({
    required String id,
    required TicketStatus status,
  });
}
