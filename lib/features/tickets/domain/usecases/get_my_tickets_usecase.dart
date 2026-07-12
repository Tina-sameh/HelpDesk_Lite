import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class GetMyTicketsUseCase {
  const GetMyTicketsUseCase(this._repository);

  final TicketRepository _repository;

  Future<List<Ticket>> call() => _repository.getMyTickets();
}
