import '../../../../core/enums/ticket_priority.dart';
import '../../../../core/enums/ticket_status.dart';
import '../../../../core/network/api_exception.dart';
import '../models/ticket_model.dart';
import 'ticket_remote_data_source.dart';

/// Mock tickets for local development without a backend.
///
/// Seeded against the same accounts as AuthMockRemoteDataSource:
/// - emp-001 (John Employee) — creates tickets
/// - agent-001 (Sarah Agent) — gets tickets assigned
/// - mgr-001 (Mike Manager) — creates tickets, views dashboard-wide lists
class TicketMockRemoteDataSource implements TicketRemoteDataSource {
  TicketMockRemoteDataSource({required this.currentUserId});

  /// Resolves the id of the currently authenticated mock user. A real
  /// backend would infer this from the auth token instead.
  final String? Function() currentUserId;

  static final DateTime _now = DateTime.now();

  static final List<TicketModel> _tickets = [
    TicketModel(
      id: 'TCK-1001',
      title: 'Cannot access VPN',
      description: 'VPN client fails to connect from home network since this morning.',
      status: TicketStatus.open,
      priority: TicketPriority.high,
      createdById: 'emp-001',
      createdByName: 'John Employee',
      createdAt: _now.subtract(const Duration(days: 2)),
      updatedAt: _now.subtract(const Duration(days: 2)),
    ),
    TicketModel(
      id: 'TCK-1002',
      title: 'Laptop running slow',
      description: 'Laptop takes over 10 minutes to boot and apps freeze frequently.',
      status: TicketStatus.inProgress,
      priority: TicketPriority.medium,
      createdById: 'emp-001',
      createdByName: 'John Employee',
      assignedToId: 'agent-001',
      assignedToName: 'Sarah Agent',
      createdAt: _now.subtract(const Duration(days: 5)),
      updatedAt: _now.subtract(const Duration(days: 1)),
    ),
    TicketModel(
      id: 'TCK-1003',
      title: 'Email sync issue',
      description: 'Outlook stopped syncing new emails on mobile device.',
      status: TicketStatus.resolved,
      priority: TicketPriority.low,
      createdById: 'emp-001',
      createdByName: 'John Employee',
      assignedToId: 'agent-001',
      assignedToName: 'Sarah Agent',
      createdAt: _now.subtract(const Duration(days: 10)),
      updatedAt: _now.subtract(const Duration(days: 1)),
    ),
    TicketModel(
      id: 'TCK-1004',
      title: 'Server outage - payroll system',
      description: 'Payroll system has been unreachable, exceeding the SLA window.',
      status: TicketStatus.delayed,
      priority: TicketPriority.high,
      createdById: 'emp-001',
      createdByName: 'John Employee',
      assignedToId: 'agent-001',
      assignedToName: 'Sarah Agent',
      createdAt: _now.subtract(const Duration(days: 7)),
      updatedAt: _now.subtract(const Duration(hours: 6)),
    ),
    TicketModel(
      id: 'TCK-1005',
      title: 'Printer offline in HR',
      description: 'Shared printer on the 3rd floor is showing offline for everyone.',
      status: TicketStatus.open,
      priority: TicketPriority.medium,
      createdById: 'mgr-001',
      createdByName: 'Mike Manager',
      createdAt: _now.subtract(const Duration(days: 1)),
      updatedAt: _now.subtract(const Duration(days: 1)),
    ),
    TicketModel(
      id: 'TCK-1006',
      title: 'Password reset request',
      description: 'New hire needs a password reset for the intranet portal.',
      status: TicketStatus.inProgress,
      priority: TicketPriority.low,
      createdById: 'mgr-001',
      createdByName: 'Mike Manager',
      assignedToId: 'agent-001',
      assignedToName: 'Sarah Agent',
      createdAt: _now.subtract(const Duration(days: 3)),
      updatedAt: _now.subtract(const Duration(hours: 12)),
    ),
    TicketModel(
      id: 'TCK-1007',
      title: 'Network latency in Cairo office',
      description: 'Users report high latency on internal tools since last week.',
      status: TicketStatus.delayed,
      priority: TicketPriority.high,
      createdById: 'mgr-001',
      createdByName: 'Mike Manager',
      assignedToId: 'agent-001',
      assignedToName: 'Sarah Agent',
      createdAt: _now.subtract(const Duration(days: 9)),
      updatedAt: _now.subtract(const Duration(hours: 3)),
    ),
  ];

  int _nextId = 1008;

  @override
  Future<List<TicketModel>> getMyTickets() async {
    await _delay();
    final userId = currentUserId();
    return _tickets.where((t) => t.createdById == userId).toList();
  }

  @override
  Future<List<TicketModel>> getAssignedTickets() async {
    await _delay();
    final userId = currentUserId();
    return _tickets.where((t) => t.assignedToId == userId).toList();
  }

  @override
  Future<List<TicketModel>> getOpenTickets() async {
    await _delay();
    return _tickets.where((t) => t.status == TicketStatus.open).toList();
  }

  @override
  Future<List<TicketModel>> getDelayedTickets() async {
    await _delay();
    return _tickets.where((t) => t.status == TicketStatus.delayed).toList();
  }

  @override
  Future<List<TicketModel>> getAllTickets() async {
    await _delay();
    return List<TicketModel>.from(_tickets);
  }

  @override
  Future<TicketModel> getTicketById(String id) async {
    await _delay();
    for (final ticket in _tickets) {
      if (ticket.id == id) return ticket;
    }
    throw const NotFoundException(message: 'Ticket not found.');
  }

  @override
  Future<TicketModel> createTicket({
    required String title,
    required String description,
    required TicketPriority priority,
  }) async {
    await _delay();

    final userId = currentUserId();
    final now = DateTime.now();
    final ticket = TicketModel(
      id: 'TCK-${_nextId++}',
      title: title,
      description: description,
      status: TicketStatus.open,
      priority: priority,
      createdById: userId ?? 'unknown',
      createdByName: _resolveName(userId),
      createdAt: now,
      updatedAt: now,
    );

    _tickets.add(ticket);
    return ticket;
  }

  @override
  Future<TicketModel> updateTicketStatus({
    required String id,
    required TicketStatus status,
  }) async {
    await _delay();

    final index = _tickets.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw const NotFoundException(message: 'Ticket not found.');
    }

    final existing = _tickets[index];
    final updated = TicketModel(
      id: existing.id,
      title: existing.title,
      description: existing.description,
      status: status,
      priority: existing.priority,
      createdById: existing.createdById,
      createdByName: existing.createdByName,
      assignedToId: existing.assignedToId,
      assignedToName: existing.assignedToName,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );

    _tickets[index] = updated;
    return updated;
  }

  String _resolveName(String? userId) {
    switch (userId) {
      case 'emp-001':
        return 'John Employee';
      case 'agent-001':
        return 'Sarah Agent';
      case 'mgr-001':
        return 'Mike Manager';
      default:
        return 'Unknown User';
    }
  }

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 500));
}
