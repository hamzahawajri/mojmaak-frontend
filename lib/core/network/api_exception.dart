/// Thrown when the backend responds with `success: false`, or when the
/// request otherwise fails (timeout, no connection, etc). [message] is
/// suitable for showing directly in the UI.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
