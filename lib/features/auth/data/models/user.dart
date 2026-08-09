class User {
  const User({
    required this.publicId,
    required this.fullName,
    required this.email,
    this.phone,
    required this.isActive,
    required this.isBlocked,
    this.roles = const [],
  });

  final String publicId;
  final String fullName;
  final String email;
  final String? phone;
  final bool isActive;
  final bool isBlocked;
  final List<String> roles;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      publicId: json['public_id'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      isBlocked: json['is_blocked'] as bool? ?? false,
      roles:
          (json['roles'] as List<dynamic>?)
              ?.map((role) => role as String)
              .toList() ??
          const [],
    );
  }
}
