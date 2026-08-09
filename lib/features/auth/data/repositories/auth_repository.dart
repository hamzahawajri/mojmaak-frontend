import '../../../../core/network/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/login_response.dart';
import '../models/user.dart';

class AuthRepository {
  AuthRepository({ApiClient? apiClient, TokenStorage? tokenStorage})
    : _apiClient = apiClient ?? ApiClient(),
      _tokenStorage = tokenStorage ?? TokenStorage();

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      ),
    );
    final loginResponse = LoginResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
    await _tokenStorage.saveToken(loginResponse.accessToken);
    return loginResponse;
  }

  Future<LoginResponse> register({
    required String fullName,
    required String email,
    String? phone,
    required String password,
    required String apartmentPublicId,
    String? relationshipType,
    bool? isPrimary,
  }) async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.post(
        '/auth/register',
        data: {
          'full_name': fullName,
          'email': email,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
          'password': password,
          'apartment_public_id': apartmentPublicId,
          'relationship_type': ?relationshipType,
          'is_primary': ?isPrimary,
        },
      ),
    );
    final registerResponse = LoginResponse.fromJson(
      response.data as Map<String, dynamic>,
    );
    await _tokenStorage.saveToken(registerResponse.accessToken);
    return registerResponse;
  }

  Future<User> getCurrentUser() async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.get('/auth/me'),
    );
    return User.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> logout() => _tokenStorage.deleteToken();

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _apiClient.guard(
      () => _apiClient.dio.post(
        '/auth/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      ),
    );
  }
}
