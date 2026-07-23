class UserModel {
  const UserModel({
    required this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.organization,
    this.role,
    this.enabled = true,
  });

  final String email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? organization;
  final String? role;
  final bool enabled;

  bool get isAdmin => role == 'ADMIN';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      email: json['email'] as String? ?? '',
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      phone: json['phone'] as String?,
      organization: json['organization'] as String?,
      role: json['role'] as String?,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toProfileJson() {
    return <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'organization': organization,
    };
  }

  String get displayName {
    final String fullName = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    return fullName.isEmpty ? email : fullName;
  }
}
