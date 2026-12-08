/// The three roles defined by the backend `Role` enum.
enum UserRole {
  admin('ADMIN'),
  coordinator('COORDINATOR'),
  volunteer('VOLUNTEER');

  const UserRole(this.apiValue);

  /// Exact value used by the API.
  final String apiValue;

  /// Translation key, e.g. `'role_admin'.tr`.
  String get labelKey => 'role_$name';

  bool get isStaff => this == admin || this == coordinator;

  /// Unknown values fall back to the least-privileged role. This only
  /// affects what the UI shows; the server enforces real permissions.
  static UserRole fromApi(Object? value) {
    final v = value?.toString().toUpperCase();
    return UserRole.values.firstWhere(
      (r) => r.apiValue == v,
      orElse: () => UserRole.volunteer,
    );
  }

  static const staff = [admin, coordinator];
  static const all = UserRole.values;
}
