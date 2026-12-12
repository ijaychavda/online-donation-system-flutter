import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { donor, admin }

class AppUser {
  final String userId;
  final String fullName;
  final String email;
  final String? phone;
  final String? profileImage;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final UserRole role;
  final DateTime createdAt;

  const AppUser({
    required this.userId,
    required this.fullName,
    required this.email,
    this.phone,
    this.profileImage,
    this.address,
    this.city,
    this.state,
    this.country,
    this.role = UserRole.donor,
    required this.createdAt,
  });

  AppUser copyWith({
    String? fullName,
    String? phone,
    String? profileImage,
    String? address,
    String? city,
    String? state,
    String? country,
    UserRole? role,
  }) {
    return AppUser(
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      role: role ?? this.role,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'role': role.name,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      userId: json['userId'] as String,
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      profileImage: json['profileImage'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      role: _roleFromString(json['role'] as String?),
      createdAt: _toDateTime(json['createdAt']),
    );
  }
}

UserRole _roleFromString(String? value) {
  return value == UserRole.admin.name ? UserRole.admin : UserRole.donor;
}

DateTime _toDateTime(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}
