class User {
  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String? phoneNumber;
  final String? profilePicture;
  final String? companyId;
  final String? licenseNumber;
  final DateTime? licenseExpiry;
  final bool isActive;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.phoneNumber,
    this.profilePicture,
    this.companyId,
    this.licenseNumber,
    this.licenseExpiry,
    this.isActive = true,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      role: json['role'] ?? 'driver',
      phoneNumber: json['phone_number'],
      profilePicture: json['profile_picture'],
      companyId: json['company']?.toString(),
      licenseNumber: json['license_number'],
      licenseExpiry: json['license_expiry'] != null
          ? DateTime.parse(json['license_expiry'])
          : null,
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'role': role,
      'phone_number': phoneNumber,
      'profile_picture': profilePicture,
      'company': companyId,
      'license_number': licenseNumber,
      'license_expiry': licenseExpiry?.toIso8601String(),
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
