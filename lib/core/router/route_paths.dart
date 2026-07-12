class RoutePaths {
  RoutePaths._();

  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String myTickets = '/tickets/my';
  static const String createTicket = '/tickets/create';
  static const String assignedTickets = '/tickets/assigned';
  static const String openTickets = '/tickets/open';
  static const String delayedTickets = '/tickets/delayed';
  static const String ticketDetailPattern = '/tickets/:id';
  static String ticketDetail(String id) => '/tickets/$id';
}
