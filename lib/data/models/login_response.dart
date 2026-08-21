class LoginResponse {
  final int id;
  final String username;
  final String email;
  final String accessToken;

  LoginResponse({
    required this.id,
    required this.username,
    required this.email,
    required this.accessToken,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      accessToken: json['accessToken'] ?? '',
    );
  }
}