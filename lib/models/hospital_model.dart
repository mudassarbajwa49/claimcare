// lib/models/hospital_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalModel {
  final String id;
  final String userId;
  final String hospitalName;
  final String doctorOrStaffName;
  final String email;
  final String phone;
  final String licenseNumber;
  final String? department;
  final String? address;
  final String verificationStatus;
  final String? createdByAdminId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  HospitalModel({
    required this.id,
    required this.userId,
    required this.hospitalName,
    required this.doctorOrStaffName,
    required this.email,
    required this.phone,
    required this.licenseNumber,
    this.department,
    this.address,
    this.verificationStatus = 'pending',
    this.createdByAdminId,
    this.createdAt,
    this.updatedAt,
  });

  factory HospitalModel.fromMap(Map<String, dynamic> map, String id) {
    return HospitalModel(
      id: id,
      userId: map['userId'] ?? '',
      hospitalName: map['hospitalName'] ?? '',
      doctorOrStaffName: map['doctorOrStaffName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      licenseNumber: map['licenseNumber'] ?? '',
      department: map['department'],
      address: map['address'],
      verificationStatus: map['verificationStatus'] ?? 'pending',
      createdByAdminId: map['createdByAdminId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'hospitalName': hospitalName,
      'doctorOrStaffName': doctorOrStaffName,
      'email': email,
      'phone': phone,
      'licenseNumber': licenseNumber,
      'department': department,
      'address': address,
      'verificationStatus': verificationStatus,
      'createdByAdminId': createdByAdminId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  String get displayName => '$hospitalName - $doctorOrStaffName';
}
