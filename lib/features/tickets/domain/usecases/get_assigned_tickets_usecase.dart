import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class GetAssignedTicketsUseCase {
  const GetAssignedTicketsUseCase(this._repository);

  final TicketRepository _repository;

  Future<List<Ticket>> call() => _repository.getAssignedTickets();
}
