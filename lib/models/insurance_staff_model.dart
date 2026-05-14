// lib/models/insurance_staff_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class InsuranceStaffModel {
  final String id;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String companyName;
  final String staffCode;
  final String? department;
  final String? officeAddress;
  final String verificationStatus;
  final String? createdByAdminId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  InsuranceStaffModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.companyName,
    required this.staffCode,
    this.department,
    this.officeAddress,
    this.verificationStatus = 'pending',
    this.createdByAdminId,
    this.createdAt,
    this.updatedAt,
  });

  factory InsuranceStaffModel.fromMap(Map<String, dynamic> map, String id) {
    return InsuranceStaffModel(
      id: id,
      userId: map['userId'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      companyName: map['companyName'] ?? '',
      staffCode: map['staffCode'] ?? '',
      department: map['department'],
      officeAddress: map['officeAddress'],
      verificationStatus: map['verificationStatus'] ?? 'pending',
      createdByAdminId: map['createdByAdminId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'companyName': companyName,
      'staffCode': staffCode,
      'department': department,
      'officeAddress': officeAddress,
      'verificationStatus': verificationStatus,
      'createdByAdminId': createdByAdminId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
