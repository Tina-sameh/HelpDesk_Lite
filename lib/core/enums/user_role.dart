enum UserRole {
  employee('employee', 'Employee'),
  agent('agent', 'Support Agent'),
  manager('manager', 'Manager');

  const UserRole(this.value, this.label);

  final String value;
  final String label;

  static UserRole? fromString(String? value) {
    if (value == null) return null;
    for (final role in UserRole.values) {
      if (role.value == value) return role;
    }
    return null;
  }
}
