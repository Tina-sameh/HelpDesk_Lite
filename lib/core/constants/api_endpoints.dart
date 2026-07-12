class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // Tickets
  static const String tickets = '/tickets';
  static String ticketById(String id) => '/tickets/$id';
  static const String myTickets = '/tickets/my';
  static const String assignedTickets = '/tickets/assigned';

  // Dashboard
  static const String dashboardStats = '/dashboard/stats';
  static const String openTickets = '/dashboard/open-tickets';
  static const String delayedTickets = '/dashboard/delayed-tickets';
}
