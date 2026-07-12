import '../../../../core/enums/ticket_priority.dart';
import '../../../../core/enums/ticket_status.dart';
import '../../domain/entities/ticket.dart';

class TicketModel {
  const TicketModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.createdById,
    required this.createdByName,
    required this.createdAt,
    required this.updatedAt,
    this.assignedToId,
    this.assignedToName,
  });

  final String id;
  final String title;
  final String description;
  final TicketStatus status;
  final TicketPriority priority;
  final String createdById;
  final String createdByName;
  final String? assignedToId;
  final String? assignedToName;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: TicketStatus.fromString(json['status'] as String?) ?? TicketStatus.open,
      priority: TicketPriority.fromString(json['priority'] as String?) ?? TicketPriority.medium,
      createdById: json['created_by_id']?.toString() ?? json['createdById']?.toString() ?? '',
      createdByName: json['created_by_name'] as String? ?? json['createdByName'] as String? ?? '',
      assignedToId: json['assigned_to_id']?.toString() ?? json['assignedToId']?.toString(),
      assignedToName: json['assigned_to_name'] as String? ?? json['assignedToName'] as String?,
      createdAt: DateTime.tryParse(
            json['created_at'] as String? ?? json['createdAt'] as String? ?? '',
          ) ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(
            json['updated_at'] as String? ?? json['updatedAt'] as String? ?? '',
          ) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.value,
      'priority': priority.value,
      'created_by_id': createdById,
      'created_by_name': createdByName,
      'assigned_to_id': assignedToId,
      'assigned_to_name': assignedToName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Ticket toEntity() {
    return Ticket(
      id: id,
      title: title,
      description: description,
      status: status,
      priority: priority,
      createdById: createdById,
      createdByName: createdByName,
      assignedToId: assignedToId,
      assignedToName: assignedToName,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory TicketModel.fromEntity(Ticket ticket) {
    return TicketModel(
      id: ticket.id,
      title: ticket.title,
      description: ticket.description,
      status: ticket.status,
      priority: ticket.priority,
      createdById: ticket.createdById,
      createdByName: ticket.createdByName,
      assignedToId: ticket.assignedToId,
      assignedToName: ticket.assignedToName,
      createdAt: ticket.createdAt,
      updatedAt: ticket.updatedAt,
    );
  }
}
