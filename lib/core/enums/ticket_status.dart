enum TicketStatus {
  open('open', 'Open'),
  inProgress('in_progress', 'In Progress'),
  resolved('resolved', 'Resolved'),
  delayed('delayed', 'Delayed');

  const TicketStatus(this.value, this.label);

  final String value;
  final String label;

  static TicketStatus? fromString(String? value) {
    if (value == null) return null;
    for (final status in TicketStatus.values) {
      if (status.value == value) return status;
    }
    return null;
  }
}
