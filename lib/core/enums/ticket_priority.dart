enum TicketPriority {
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High');

  const TicketPriority(this.value, this.label);

  final String value;
  final String label;

  static TicketPriority? fromString(String? value) {
    if (value == null) return null;
    for (final priority in TicketPriority.values) {
      if (priority.value == value) return priority;
    }
    return null;
  }
}
