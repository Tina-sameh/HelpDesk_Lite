import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class GetOpenTicketsUseCase {
  const GetOpenTicketsUseCase(this._repository);

  final TicketRepository _repository;

  Future<List<Ticket>> call() => _repository.getOpenTickets();
}
