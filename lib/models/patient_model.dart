// lib/models/patient_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientModel {
  final String id;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String cnic;
  final String? dob;
  final String? gender;
  final String? address;
  final String? insurancePolicyId;
  final String? insuranceCompanyName;
  final String? emergencyContact;
  final String? createdByAdminId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PatientModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.cnic,
    this.dob,
    this.gender,
    this.address,
    this.insurancePolicyId,
    this.insuranceCompanyName,
    this.emergencyContact,
    this.createdByAdminId,
    this.createdAt,
    this.updatedAt,
  });

  factory PatientModel.fromMap(Map<String, dynamic> map, String id) {
    return PatientModel(
      id: id,
      userId: map['userId'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      cnic: map['cnic'] ?? '',
      dob: map['dob'],
      gender: map['gender'],
      address: map['address'],
      insurancePolicyId: map['insurancePolicyId'],
      insuranceCompanyName: map['insuranceCompanyName'],
      emergencyContact: map['emergencyContact'],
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
      'cnic': cnic,
      'dob': dob,
      'gender': gender,
      'address': address,
      'insurancePolicyId': insurancePolicyId,
      'insuranceCompanyName': insuranceCompanyName,
      'emergencyContact': emergencyContact,
      'createdByAdminId': createdByAdminId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  PatientModel copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? emergencyContact,
    String? insurancePolicyId,
    String? insuranceCompanyName,
  }) {
    return PatientModel(
      id: id,
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      cnic: cnic,
      dob: dob,
      gender: gender,
      address: address ?? this.address,
      insurancePolicyId: insurancePolicyId ?? this.insurancePolicyId,
      insuranceCompanyName: insuranceCompanyName ?? this.insuranceCompanyName,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      createdByAdminId: createdByAdminId,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
