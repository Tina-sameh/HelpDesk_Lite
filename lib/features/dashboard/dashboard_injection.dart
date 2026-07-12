import '../../core/constants/app_constants.dart';
import '../../core/network/dio_client.dart';
import '../tickets/domain/repositories/ticket_repository.dart';
import 'data/datasources/dashboard_mock_remote_data_source.dart';
import 'data/datasources/dashboard_remote_data_source.dart';
import 'data/datasources/dashboard_remote_data_source_impl.dart';
import 'data/repositories/dashboard_repository_impl.dart';
import 'domain/repositories/dashboard_repository.dart';
import 'domain/usecases/get_dashboard_stats_usecase.dart';
import 'presentation/providers/dashboard_provider.dart';

class DashboardInjection {
  DashboardInjection._();

  static DashboardProvider createProvider({required DashboardRepository repository}) {
    return DashboardProvider(
      getDashboardStatsUseCase: GetDashboardStatsUseCase(repository),
    );
  }

  static DashboardRepository createRepository({
    required DioClient dioClient,
    required TicketRepository ticketRepository,
  }) {
    final DashboardRemoteDataSource remoteDataSource = AppConstants.useMockApi
        ? DashboardMockRemoteDataSource(ticketRepository: ticketRepository)
        : DashboardRemoteDataSourceImpl(dioClient);

    return DashboardRepositoryImpl(remoteDataSource: remoteDataSource);
  }
}
