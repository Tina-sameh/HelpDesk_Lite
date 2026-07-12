import '../../../../core/enums/ticket_priority.dart';
import '../../../../core/enums/ticket_status.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../datasources/ticket_remote_data_source.dart';

class TicketRepositoryImpl implements TicketRepository {
  TicketRepositoryImpl({required TicketRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final TicketRemoteDataSource _remoteDataSource;

  @override
  Future<List<Ticket>> getMyTickets() async {
    final models = await _remoteDataSource.getMyTickets();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Ticket>> getAssignedTickets() async {
    final models = await _remoteDataSource.getAssignedTickets();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Ticket>> getOpenTickets() async {
    final models = await _remoteDataSource.getOpenTickets();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Ticket>> getDelayedTickets() async {
    final models = await _remoteDataSource.getDelayedTickets();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Ticket>> getAllTickets() async {
    final models = await _remoteDataSource.getAllTickets();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Ticket> getTicketById(String id) async {
    final model = await _remoteDataSource.getTicketById(id);
    return model.toEntity();
  }

  @override
  Future<Ticket> createTicket({
    required String title,
    required String description,
    required TicketPriority priority,
  }) async {
    final model = await _remoteDataSource.createTicket(
      title: title,
      description: description,
      priority: priority,
    );
    return model.toEntity();
  }

  @override
  Future<Ticket> updateTicketStatus({
    required String id,
    required TicketStatus status,
  }) async {
    final model = await _remoteDataSource.updateTicketStatus(id: id, status: status);
    return model.toEntity();
  }
}
