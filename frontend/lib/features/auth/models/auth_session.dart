import 'user.dart';

/// Result of a successful sign-in: `{ accessToken, user }`.
class AuthSession {
  const AuthSession({required this.accessToken, required this.user});

  final String accessToken;
  final User user;

  /// Returns null when the payload does not contain a token and a user
  /// (for example if registration does not sign the user in).
  static AuthSession? tryParse(Object? data) {
    if (data is! Map) return null;
    final token = data['accessToken'];
    final user = data['user'];
    if (token is! String || token.isEmpty || user is! Map) return null;
    return AuthSession(
      accessToken: token,
      user: User.fromJson(Map<String, dynamic>.from(user)),
    );
  }
}

/// Body of `POST /auth/register` (volunteer self-registration).
class RegisterRequest {
  const RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
  });

  final String name;
  final String email;
  final String password;
  final String? phone;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'password': password,
    if (phone != null && phone!.isNotEmpty) 'phone': phone,
  };
}
