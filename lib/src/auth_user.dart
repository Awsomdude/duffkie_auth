class AuthUser {
  final String sub;
  final String email;
  final String username;

  const AuthUser({
    required this.sub,
    required this.email,
    required this.username,
  });

  factory AuthUser.fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthUser(
      sub: json['sub'] as String,
      email: json['email'] as String,
      username: json['preferredUsername'] as String,
    );
  }
}