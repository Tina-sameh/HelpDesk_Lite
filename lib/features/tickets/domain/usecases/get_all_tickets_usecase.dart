import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class GetAllTicketsUseCase {
  const GetAllTicketsUseCase(this._repository);

  final TicketRepository _repository;

  Future<List<Ticket>> call() => _repository.getAllTickets();
}
