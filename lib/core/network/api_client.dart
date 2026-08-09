import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';

import '../navigation/navigation_service.dart';
import '../storage/token_storage.dart';
import 'api_config.dart';
import 'api_exception.dart';

/// Wraps a [Dio] instance configured for the backend's response envelope:
/// `{ success, message, data }` on every endpoint.
///
/// - Attaches `Authorization: Bearer <token>` from [TokenStorage] to every
///   request (when a token is present).
/// - Unwraps the `data` field on 2xx responses, so callers work directly
///   with the payload instead of the envelope.
/// - On a 401, clears the stored token and redirects to /login.
/// - [guard] converts Dio/network failures into an [ApiException] carrying
///   the backend's error message (or a generic fallback).
class ApiClient {
  ApiClient({TokenStorage? tokenStorage})
    : _tokenStorage = tokenStorage ?? TokenStorage(),
      dio = Dio(BaseOptions(baseUrl: apiBaseUrl)) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          final body = response.data;
          if (body is Map<String, dynamic> && body.containsKey('data')) {
            response.data = body['data'];
          }
          handler.next(response);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _tokenStorage.deleteToken();
            final context = rootNavigatorKey.currentContext;
            if (context != null && context.mounted) {
              GoRouter.of(context).go('/login');
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio dio;
  final TokenStorage _tokenStorage;

  /// Runs [call], translating any [DioException] into an [ApiException]
  /// with the backend's `message` (falling back to a generic message).
  Future<T> guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final body = e.response?.data;
      final message = (body is Map && body['message'] is String)
          ? body['message'] as String
          : 'Something went wrong. Please try again.';
      throw ApiException(message);
    }
  }
}
