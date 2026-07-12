import '../../../../core/enums/ticket_status.dart';
import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class UpdateTicketStatusUseCase {
  const UpdateTicketStatusUseCase(this._repository);

  final TicketRepository _repository;

  Future<Ticket> call({
    required String id,
    required TicketStatus status,
  }) {
    return _repository.updateTicketStatus(id: id, status: status);
  }
}
