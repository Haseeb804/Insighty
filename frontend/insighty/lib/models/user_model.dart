import 'package:flutter/foundation.dart';
import 'company_profile.dart';
import 'student_profile.dart';

class UserModel {
  final int? id;
  final String firebaseUid;
  final String email;
  final String displayName;
  final String userType;
  final String? phone;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final CompanyProfile? companyProfile;
  final StudentProfile? studentProfile;

  UserModel({
    this.id,
    required this.firebaseUid,
    required this.email,
    required this.displayName,
    required this.userType,
    this.phone,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.companyProfile,
    this.studentProfile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      firebaseUid: json['firebase_uid'],
      email: json['email'],
      displayName: json['display_name'],
      userType: json['user_type'],
      phone: json['phone'],
      profileImageUrl: json['profile_image_url'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      isActive: json['is_active'] ?? true,
      companyProfile: json['company_name'] != null ? CompanyProfile.fromJson(json) : null,
      studentProfile: json['university'] != null ? StudentProfile.fromJson(json) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firebase_uid': firebaseUid,
      'email': email,
      'display_name': displayName,
      'user_type': userType,
      'phone': phone,
      'profile_image_url': profileImageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_active': isActive,
    };
  }

  bool get isCompany => userType == 'company';
  bool get isStudent => userType == 'student';
}