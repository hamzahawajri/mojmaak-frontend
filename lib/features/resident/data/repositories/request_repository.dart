import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/api_client.dart';
import '../models/maintenance_category.dart';
import '../models/maintenance_request.dart';

class RequestRepository {
  RequestRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<MaintenanceCategory>> listCategories() async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.get('/maintenance/categories'),
    );
    return (response.data as List)
        .map(
          (item) => MaintenanceCategory.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<MaintenanceRequest>> listMyRequests() async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.get('/maintenance/requests/mine'),
    );
    return (response.data as List)
        .map(
          (item) => MaintenanceRequest.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<MaintenanceRequest> createRequest({
    required String categoryPublicId,
    required String title,
    String? description,
    List<XFile>? images,
  }) async {
    final imageFiles = <MultipartFile>[];
    if (images != null) {
      for (final image in images) {
        imageFiles.add(
          await MultipartFile.fromFile(image.path, filename: image.name),
        );
      }
    }

    final formData = FormData.fromMap({
      'category_public_id': categoryPublicId,
      'title': title,
      if (description != null && description.isNotEmpty)
        'description': description,
      if (imageFiles.isNotEmpty) 'images': imageFiles,
    });

    final response = await _apiClient.guard(
      () => _apiClient.dio.post('/maintenance/requests', data: formData),
    );
    return MaintenanceRequest.fromJson(response.data as Map<String, dynamic>);
  }

  Future<MaintenanceRequest> cancelRequest(String publicId) async {
    final response = await _apiClient.guard(
      () => _apiClient.dio.patch('/maintenance/requests/$publicId/cancel'),
    );
    return MaintenanceRequest.fromJson(response.data as Map<String, dynamic>);
  }
}
