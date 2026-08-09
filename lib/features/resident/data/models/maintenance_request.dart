class RequestCategory {
  const RequestCategory({required this.publicId, required this.name});

  final String publicId;
  final String name;

  factory RequestCategory.fromJson(Map<String, dynamic> json) {
    return RequestCategory(
      publicId: json['public_id'] as String,
      name: json['name'] as String,
    );
  }
}

class RequestTechnician {
  const RequestTechnician({required this.publicId, required this.fullName});

  final String publicId;
  final String fullName;

  factory RequestTechnician.fromJson(Map<String, dynamic> json) {
    return RequestTechnician(
      publicId: json['public_id'] as String,
      fullName: json['full_name'] as String,
    );
  }
}

class RequestMedia {
  const RequestMedia({required this.id, required this.filePath});

  final int id;
  final String filePath;

  factory RequestMedia.fromJson(Map<String, dynamic> json) {
    return RequestMedia(
      id: json['id'] as int,
      filePath: json['file_path'] as String,
    );
  }
}

/// Mirrors the backend's `toMaintenanceRequestDTO` shape. [status] is one of
/// the raw backend values: Pending, Assigned, Accepted, Rejected,
/// InProgress, Completed, Cancelled.
class MaintenanceRequest {
  const MaintenanceRequest({
    required this.publicId,
    required this.title,
    required this.description,
    required this.status,
    required this.rejectionReason,
    required this.createdAt,
    this.category,
    this.technician,
    this.media,
  });

  final String publicId;
  final String title;
  final String? description;
  final String status;
  final String? rejectionReason;
  final DateTime createdAt;
  final RequestCategory? category;
  final RequestTechnician? technician;
  final List<RequestMedia>? media;

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    return MaintenanceRequest(
      publicId: json['public_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      status: json['status'] as String,
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      category: json['category'] != null
          ? RequestCategory.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      technician: json['technician'] != null
          ? RequestTechnician.fromJson(
              json['technician'] as Map<String, dynamic>,
            )
          : null,
      media: (json['media'] as List<dynamic>?)
          ?.map((item) => RequestMedia.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
