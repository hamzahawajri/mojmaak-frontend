class MaintenanceCategory {
  const MaintenanceCategory({required this.publicId, required this.name});

  final String publicId;
  final String name;

  factory MaintenanceCategory.fromJson(Map<String, dynamic> json) {
    return MaintenanceCategory(
      publicId: json['public_id'] as String,
      name: json['name'] as String,
    );
  }
}
