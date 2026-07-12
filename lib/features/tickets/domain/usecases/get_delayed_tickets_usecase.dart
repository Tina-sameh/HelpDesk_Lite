import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class GetDelayedTicketsUseCase {
  const GetDelayedTicketsUseCase(this._repository);

  final TicketRepository _repository;

  Future<List<Ticket>> call() => _repository.getDelayedTickets();
}
