import '../../../core/extensions/date_ext.dart';
import '../../../core/models/user_role.dart';

/// The signed-in account, as returned by `POST /auth/login` (`data.user`)
/// and `GET /auth/me`.
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.avatarUrl,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? phone;
  final String? avatarUrl;
  final bool isActive;
  final DateTime? createdAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isCoordinator => role == UserRole.coordinator;
  bool get isVolunteer => role == UserRole.volunteer;
  bool get isStaff => role.isStaff;

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    email: '${json['email'] ?? ''}',
    role: UserRole.fromApi(json['role']),
    phone: json['phone'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    isActive: json['isActive'] as bool? ?? true,
    createdAt: parseApiDate(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.apiValue,
    'phone': phone,
    'avatarUrl': avatarUrl,
    'isActive': isActive,
    'createdAt': createdAt?.toIso8601String(),
  };
}
