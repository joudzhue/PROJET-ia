class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.tokenType,
  });

  final String token;
  final String tokenType;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String? ?? '',
      tokenType: json['tokenType'] as String? ?? 'Bearer',
    );
  }
}
