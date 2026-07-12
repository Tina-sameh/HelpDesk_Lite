import '../../../../core/enums/ticket_priority.dart';
import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class CreateTicketUseCase {
  const CreateTicketUseCase(this._repository);

  final TicketRepository _repository;

  Future<Ticket> call({
    required String title,
    required String description,
    required TicketPriority priority,
  }) {
    return _repository.createTicket(
      title: title.trim(),
      description: description.trim(),
      priority: priority,
    );
  }
}
