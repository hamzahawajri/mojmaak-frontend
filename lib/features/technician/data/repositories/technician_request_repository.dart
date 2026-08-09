import '../../../../core/network/api_client.dart';
import '../../../resident/data/models/maintenance_request.dart';

class TechnicianRequestRepository {
  TechnicianRequestRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<MaintenanceRequest>> listAssigned() async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.get('/maintenance/requests/assigned'),
    );
    return (response.data as List)
        .map(
          (item) => MaintenanceRequest.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<MaintenanceRequest> acceptRequest(String publicId) async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.patch('/maintenance/requests/$publicId/accept'),
    );
    return MaintenanceRequest.fromJson(response.data as Map<String, dynamic>);
  }

  Future<MaintenanceRequest> rejectRequest(
    String publicId,
    String reason,
  ) async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.patch(
        '/maintenance/requests/$publicId/reject',
        data: {'reason': reason},
      ),
    );
    return MaintenanceRequest.fromJson(response.data as Map<String, dynamic>);
  }

  /// [status] is "InProgress" or "Completed".
  Future<MaintenanceRequest> updateStatus(
    String publicId,
    String status,
  ) async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.patch(
        '/maintenance/requests/$publicId/status',
        data: {'status': status},
      ),
    );
    return MaintenanceRequest.fromJson(response.data as Map<String, dynamic>);
  }
}
