// lib/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String status;
  final String? profileImageBase64;
  final String? profileImageType;
  final String? createdByAdminId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? profileImageUpdatedAt;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    this.profileImageBase64,
    this.profileImageType,
    this.createdByAdminId,
    this.createdAt,
    this.updatedAt,
    this.profileImageUpdatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? '',
      status: map['status'] ?? 'active',
      profileImageBase64: map['profileImageBase64'],
      profileImageType: map['profileImageType'],
      createdByAdminId: map['createdByAdminId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      profileImageUpdatedAt: (map['profileImageUpdatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
      'profileImageBase64': profileImageBase64,
      'profileImageType': profileImageType,
      'createdByAdminId': createdByAdminId,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'profileImageUpdatedAt': profileImageUpdatedAt != null ? Timestamp.fromDate(profileImageUpdatedAt!) : null,
    };
  }

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? role,
    String? status,
    String? profileImageBase64,
    String? profileImageType,
    DateTime? profileImageUpdatedAt,
  }) {
    return UserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      profileImageBase64: profileImageBase64 ?? this.profileImageBase64,
      profileImageType: profileImageType ?? this.profileImageType,
      createdByAdminId: createdByAdminId,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      profileImageUpdatedAt: profileImageUpdatedAt ?? this.profileImageUpdatedAt,
    );
  }

  bool get isActive => status == 'active';
  bool get isBlocked => status == 'blocked';
  bool get isAdmin => role == 'admin';
  bool get isPatient => role == 'patient';
  bool get isHospital => role == 'hospital';
  bool get isInsurance => role == 'insurance';
}
