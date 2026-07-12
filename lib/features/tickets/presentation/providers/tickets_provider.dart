import 'package:flutter/material.dart';

import '../../../../core/enums/ticket_priority.dart';
import '../../../../core/enums/ticket_status.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/usecases/create_ticket_usecase.dart';
import '../../domain/usecases/get_all_tickets_usecase.dart';
import '../../domain/usecases/get_assigned_tickets_usecase.dart';
import '../../domain/usecases/get_delayed_tickets_usecase.dart';
import '../../domain/usecases/get_my_tickets_usecase.dart';
import '../../domain/usecases/get_open_tickets_usecase.dart';
import '../../domain/usecases/get_ticket_by_id_usecase.dart';
import '../../domain/usecases/update_ticket_status_usecase.dart';

class TicketsProvider extends ChangeNotifier {
  TicketsProvider({
    required GetMyTicketsUseCase getMyTicketsUseCase,
    required GetAssignedTicketsUseCase getAssignedTicketsUseCase,
    required GetOpenTicketsUseCase getOpenTicketsUseCase,
    required GetDelayedTicketsUseCase getDelayedTicketsUseCase,
    required GetAllTicketsUseCase getAllTicketsUseCase,
    required GetTicketByIdUseCase getTicketByIdUseCase,
    required CreateTicketUseCase createTicketUseCase,
    required UpdateTicketStatusUseCase updateTicketStatusUseCase,
  })  : _getMyTicketsUseCase = getMyTicketsUseCase,
        _getAssignedTicketsUseCase = getAssignedTicketsUseCase,
        _getOpenTicketsUseCase = getOpenTicketsUseCase,
        _getDelayedTicketsUseCase = getDelayedTicketsUseCase,
        _getAllTicketsUseCase = getAllTicketsUseCase,
        _getTicketByIdUseCase = getTicketByIdUseCase,
        _createTicketUseCase = createTicketUseCase,
        _updateTicketStatusUseCase = updateTicketStatusUseCase;

  final GetMyTicketsUseCase _getMyTicketsUseCase;
  final GetAssignedTicketsUseCase _getAssignedTicketsUseCase;
  final GetOpenTicketsUseCase _getOpenTicketsUseCase;
  final GetDelayedTicketsUseCase _getDelayedTicketsUseCase;
  final GetAllTicketsUseCase _getAllTicketsUseCase;
  final GetTicketByIdUseCase _getTicketByIdUseCase;
  final CreateTicketUseCase _createTicketUseCase;
  final UpdateTicketStatusUseCase _updateTicketStatusUseCase;

  List<Ticket> _myTickets = [];
  List<Ticket> _assignedTickets = [];
  List<Ticket> _openTickets = [];
  List<Ticket> _delayedTickets = [];
  List<Ticket> _allTickets = [];

  bool _isLoadingMyTickets = false;
  bool _isLoadingAssignedTickets = false;
  bool _isLoadingOpenTickets = false;
  bool _isLoadingDelayedTickets = false;
  bool _isLoadingAllTickets = false;
  bool _isCreatingTicket = false;
  bool _isUpdatingStatus = false;

  String? _errorMessage;

  List<Ticket> get myTickets => _myTickets;
  List<Ticket> get assignedTickets => _assignedTickets;
  List<Ticket> get openTickets => _openTickets;
  List<Ticket> get delayedTickets => _delayedTickets;
  List<Ticket> get allTickets => _allTickets;

  bool get isLoadingMyTickets => _isLoadingMyTickets;
  bool get isLoadingAssignedTickets => _isLoadingAssignedTickets;
  bool get isLoadingOpenTickets => _isLoadingOpenTickets;
  bool get isLoadingDelayedTickets => _isLoadingDelayedTickets;
  bool get isLoadingAllTickets => _isLoadingAllTickets;
  bool get isCreatingTicket => _isCreatingTicket;
  bool get isUpdatingStatus => _isUpdatingStatus;

  String? get errorMessage => _errorMessage;

  Future<void> loadMyTickets() async {
    _isLoadingMyTickets = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myTickets = await _getMyTicketsUseCase();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
    } finally {
      _isLoadingMyTickets = false;
      notifyListeners();
    }
  }

  Future<void> loadAssignedTickets() async {
    _isLoadingAssignedTickets = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _assignedTickets = await _getAssignedTicketsUseCase();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
    } finally {
      _isLoadingAssignedTickets = false;
      notifyListeners();
    }
  }

  Future<void> loadOpenTickets() async {
    _isLoadingOpenTickets = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _openTickets = await _getOpenTicketsUseCase();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
    } finally {
      _isLoadingOpenTickets = false;
      notifyListeners();
    }
  }

  Future<void> loadDelayedTickets() async {
    _isLoadingDelayedTickets = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _delayedTickets = await _getDelayedTicketsUseCase();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
    } finally {
      _isLoadingDelayedTickets = false;
      notifyListeners();
    }
  }

  Future<void> loadAllTickets() async {
    _isLoadingAllTickets = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allTickets = await _getAllTicketsUseCase();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
    } finally {
      _isLoadingAllTickets = false;
      notifyListeners();
    }
  }

  Future<Ticket?> getTicketById(String id) async {
    try {
      return await _getTicketByIdUseCase(id);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<bool> createTicket({
    required String title,
    required String description,
    required TicketPriority priority,
  }) async {
    _isCreatingTicket = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ticket = await _createTicketUseCase(
        title: title,
        description: description,
        priority: priority,
      );
      _myTickets = [ticket, ..._myTickets];
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      return false;
    } finally {
      _isCreatingTicket = false;
      notifyListeners();
    }
  }

  Future<Ticket?> updateTicketStatus({
    required String id,
    required TicketStatus status,
  }) async {
    _isUpdatingStatus = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _updateTicketStatusUseCase(id: id, status: status);
      _replaceTicketEverywhere(updated);
      return updated;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      return null;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  void _replaceTicketEverywhere(Ticket updated) {
    _myTickets = _replaceInList(_myTickets, updated);
    _assignedTickets = _replaceInList(_assignedTickets, updated);
    _openTickets = _replaceInList(_openTickets, updated);
    _delayedTickets = _replaceInList(_delayedTickets, updated);
    _allTickets = _replaceInList(_allTickets, updated);
  }

  List<Ticket> _replaceInList(List<Ticket> tickets, Ticket updated) {
    return tickets.map((t) => t.id == updated.id ? updated : t).toList();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
