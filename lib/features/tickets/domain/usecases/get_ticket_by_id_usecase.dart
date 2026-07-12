import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class GetTicketByIdUseCase {
  const GetTicketByIdUseCase(this._repository);

  final TicketRepository _repository;

  Future<Ticket> call(String id) => _repository.getTicketById(id);
}
