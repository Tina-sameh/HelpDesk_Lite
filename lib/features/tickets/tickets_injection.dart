import '../../core/constants/app_constants.dart';
import '../../core/network/dio_client.dart';
import '../authentication/domain/repositories/auth_repository.dart';
import 'data/datasources/ticket_mock_remote_data_source.dart';
import 'data/datasources/ticket_remote_data_source.dart';
import 'data/datasources/ticket_remote_data_source_impl.dart';
import 'data/repositories/ticket_repository_impl.dart';
import 'domain/repositories/ticket_repository.dart';
import 'domain/usecases/create_ticket_usecase.dart';
import 'domain/usecases/get_all_tickets_usecase.dart';
import 'domain/usecases/get_assigned_tickets_usecase.dart';
import 'domain/usecases/get_delayed_tickets_usecase.dart';
import 'domain/usecases/get_my_tickets_usecase.dart';
import 'domain/usecases/get_open_tickets_usecase.dart';
import 'domain/usecases/get_ticket_by_id_usecase.dart';
import 'domain/usecases/update_ticket_status_usecase.dart';
import 'presentation/providers/tickets_provider.dart';

class TicketsInjection {
  TicketsInjection._();

  static TicketsProvider createProvider({required TicketRepository repository}) {
    return TicketsProvider(
      getMyTicketsUseCase: GetMyTicketsUseCase(repository),
      getAssignedTicketsUseCase: GetAssignedTicketsUseCase(repository),
      getOpenTicketsUseCase: GetOpenTicketsUseCase(repository),
      getDelayedTicketsUseCase: GetDelayedTicketsUseCase(repository),
      getAllTicketsUseCase: GetAllTicketsUseCase(repository),
      getTicketByIdUseCase: GetTicketByIdUseCase(repository),
      createTicketUseCase: CreateTicketUseCase(repository),
      updateTicketStatusUseCase: UpdateTicketStatusUseCase(repository),
    );
  }

  static TicketRepository createRepository({
    required DioClient dioClient,
    required AuthRepository authRepository,
  }) {
    final TicketRemoteDataSource remoteDataSource = AppConstants.useMockApi
        ? TicketMockRemoteDataSource(
            currentUserId: () => authRepository.cachedUser?.id,
          )
        : TicketRemoteDataSourceImpl(dioClient);

    return TicketRepositoryImpl(remoteDataSource: remoteDataSource);
  }
}
