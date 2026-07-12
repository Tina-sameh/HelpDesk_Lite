import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/dashboard_stats_model.dart';
import 'dashboard_remote_data_source.dart';

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  DashboardRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<DashboardStatsModel> getDashboardStats() async {
    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.dashboardStats,
    );

    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Invalid response from server.');
    }

    return DashboardStatsModel.fromJson(_unwrap(data));
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic> json) {
    return json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;
  }
}
