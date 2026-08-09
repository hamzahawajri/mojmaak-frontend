import 'user.dart';

/// Shared response shape for both /auth/login and /auth/register.
class LoginResponse {
  const LoginResponse({
    required this.user,
    required this.accessToken,
    required this.tokenType,
  });

  final User user;
  final String accessToken;
  final String tokenType;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
    );
  }
}
