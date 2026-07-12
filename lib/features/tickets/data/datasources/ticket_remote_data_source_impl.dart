import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/enums/ticket_priority.dart';
import '../../../../core/enums/ticket_status.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/ticket_model.dart';
import 'ticket_remote_data_source.dart';

class TicketRemoteDataSourceImpl implements TicketRemoteDataSource {
  TicketRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<TicketModel>> getMyTickets() => _getList(ApiEndpoints.myTickets);

  @override
  Future<List<TicketModel>> getAssignedTickets() => _getList(ApiEndpoints.assignedTickets);

  @override
  Future<List<TicketModel>> getOpenTickets() => _getList(ApiEndpoints.openTickets);

  @override
  Future<List<TicketModel>> getDelayedTickets() => _getList(ApiEndpoints.delayedTickets);

  @override
  Future<List<TicketModel>> getAllTickets() => _getList(ApiEndpoints.tickets);

  @override
  Future<TicketModel> getTicketById(String id) async {
    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.ticketById(id),
    );

    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Invalid response from server.');
    }

    return TicketModel.fromJson(_unwrap(data));
  }

  @override
  Future<TicketModel> createTicket({
    required String title,
    required String description,
    required TicketPriority priority,
  }) async {
    final response = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.tickets,
      data: {
        'title': title,
        'description': description,
        'priority': priority.value,
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Invalid response from server.');
    }

    return TicketModel.fromJson(_unwrap(data));
  }

  @override
  Future<TicketModel> updateTicketStatus({
    required String id,
    required TicketStatus status,
  }) async {
    final response = await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.ticketById(id),
      data: {'status': status.value},
    );

    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Invalid response from server.');
    }

    return TicketModel.fromJson(_unwrap(data));
  }

  Future<List<TicketModel>> _getList(String path) async {
    final response = await _dioClient.get<Map<String, dynamic>>(path);

    final data = response.data;
    if (data == null) {
      throw const ApiException(message: 'Invalid response from server.');
    }

    final list = data['data'] is List
        ? data['data'] as List
        : (data['tickets'] is List ? data['tickets'] as List : const []);

    return list.whereType<Map<String, dynamic>>().map(TicketModel.fromJson).toList();
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic> json) {
    return json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;
  }
}
