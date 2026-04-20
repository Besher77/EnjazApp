/// Application roles used for routing and dashboards after authentication.
enum UserRole {
  student,
  teacher,
  admin;

  String get storageName => name;

  static UserRole? fromString(String? raw) {
    if (raw == null) return null;
    for (final r in UserRole.values) {
      if (r.name == raw) return r;
    }
    return null;
  }
}
