// lib/models/claim_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ClaimModel {
  final String id;
  final String claimId;
  final String patientId;
  final String patientUserId;
  final String patientName;
  final String patientEmail;
  final String patientPhone;
  final String? hospitalId;
  final String? hospitalUserId;
  final String? hospitalName;
  final String? insuranceCompanyName;
  final String? policyId;
  final String diagnosis;
  final String treatmentDescription;
  final String? treatmentDate;
  final String? admissionDate;
  final String? dischargeDate;
  final double claimAmount;
  final double? approvedAmount;
  final String? description;
  final String status;
  final String hospitalVerificationStatus;
  final String insuranceReviewStatus;
  final String paymentStatus;
  final String? rejectionReason;
  final String? insuranceRemarks;
  final String? hospitalRemarks;
  final String? assignedHospitalUserId;
  final String? assignedInsuranceUserId;
  final String createdBy;
  final String? lastUpdatedBy;
  final DateTime? submittedAt;
  final DateTime? updatedAt;
  final DateTime? verifiedAt;
  final DateTime? reviewedAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final DateTime? paidAt;

  ClaimModel({
    required this.id,
    required this.claimId,
    required this.patientId,
    required this.patientUserId,
    required this.patientName,
    required this.patientEmail,
    required this.patientPhone,
    this.hospitalId,
    this.hospitalUserId,
    this.hospitalName,
    this.insuranceCompanyName,
    this.policyId,
    required this.diagnosis,
    required this.treatmentDescription,
    this.treatmentDate,
    this.admissionDate,
    this.dischargeDate,
    required this.claimAmount,
    this.approvedAmount,
    this.description,
    required this.status,
    this.hospitalVerificationStatus = 'pending',
    this.insuranceReviewStatus = 'pending',
    this.paymentStatus = 'pending',
    this.rejectionReason,
    this.insuranceRemarks,
    this.hospitalRemarks,
    this.assignedHospitalUserId,
    this.assignedInsuranceUserId,
    required this.createdBy,
    this.lastUpdatedBy,
    this.submittedAt,
    this.updatedAt,
    this.verifiedAt,
    this.reviewedAt,
    this.approvedAt,
    this.rejectedAt,
    this.paidAt,
  });

  factory ClaimModel.fromMap(Map<String, dynamic> map, String id) {
    return ClaimModel(
      id: id,
      claimId: map['claimId'] ?? '',
      patientId: map['patientId'] ?? '',
      patientUserId: map['patientUserId'] ?? '',
      patientName: map['patientName'] ?? '',
      patientEmail: map['patientEmail'] ?? '',
      patientPhone: map['patientPhone'] ?? '',
      hospitalId: map['hospitalId'],
      hospitalUserId: map['hospitalUserId'],
      hospitalName: map['hospitalName'],
      insuranceCompanyName: map['insuranceCompanyName'],
      policyId: map['policyId'],
      diagnosis: map['diagnosis'] ?? '',
      treatmentDescription: map['treatmentDescription'] ?? map['treatmentDetails'] ?? '',
      treatmentDate: map['treatmentDate'],
      admissionDate: map['admissionDate'],
      dischargeDate: map['dischargeDate'],
      claimAmount: (map['claimAmount'] as num?)?.toDouble() ?? (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      approvedAmount: (map['approvedAmount'] as num?)?.toDouble(),
      description: map['description'],
      status: map['status'] ?? 'submitted',
      hospitalVerificationStatus: map['hospitalVerificationStatus'] ?? 'pending',
      insuranceReviewStatus: map['insuranceReviewStatus'] ?? 'pending',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      rejectionReason: map['rejectionReason'],
      insuranceRemarks: map['insuranceRemarks'],
      hospitalRemarks: map['hospitalRemarks'],
      assignedHospitalUserId: map['assignedHospitalUserId'],
      assignedInsuranceUserId: map['assignedInsuranceUserId'],
      createdBy: map['createdBy'] ?? '',
      lastUpdatedBy: map['lastUpdatedBy'],
      submittedAt: (map['submittedAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      verifiedAt: (map['verifiedAt'] as Timestamp?)?.toDate(),
      reviewedAt: (map['reviewedAt'] as Timestamp?)?.toDate(),
      approvedAt: (map['approvedAt'] as Timestamp?)?.toDate(),
      rejectedAt: (map['rejectedAt'] as Timestamp?)?.toDate(),
      paidAt: (map['paidAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'claimId': claimId,
      'patientId': patientId,
      'patientUserId': patientUserId,
      'patientName': patientName,
      'patientEmail': patientEmail,
      'patientPhone': patientPhone,
      'hospitalId': hospitalId,
      'hospitalUserId': hospitalUserId,
      'hospitalName': hospitalName,
      'insuranceCompanyName': insuranceCompanyName,
      'policyId': policyId,
      'diagnosis': diagnosis,
      'treatmentDescription': treatmentDescription,
      'treatmentDate': treatmentDate,
      'admissionDate': admissionDate,
      'dischargeDate': dischargeDate,
      'claimAmount': claimAmount,
      'approvedAmount': approvedAmount,
      'description': description,
      'status': status,
      'hospitalVerificationStatus': hospitalVerificationStatus,
      'insuranceReviewStatus': insuranceReviewStatus,
      'paymentStatus': paymentStatus,
      'rejectionReason': rejectionReason,
      'insuranceRemarks': insuranceRemarks,
      'hospitalRemarks': hospitalRemarks,
      'assignedHospitalUserId': assignedHospitalUserId,
      'assignedInsuranceUserId': assignedInsuranceUserId,
      'createdBy': createdBy,
      'lastUpdatedBy': lastUpdatedBy,
      'submittedAt': submittedAt != null ? Timestamp.fromDate(submittedAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'verifiedAt': verifiedAt != null ? Timestamp.fromDate(verifiedAt!) : null,
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'rejectedAt': rejectedAt != null ? Timestamp.fromDate(rejectedAt!) : null,
      'paidAt': paidAt != null ? Timestamp.fromDate(paidAt!) : null,
    };
  }

  /// From the patient's perspective:
  /// - Approved = insurance approved it (includes payment stages too)
  /// - Rejected = rejected at any stage
  /// - Pending  = still being reviewed somewhere
  bool get isApproved => status == 'approved' ||
      status == 'payment_processing' ||
      status == 'paid' ||
      status == 'completed';
  bool get isRejected => status == 'rejected' || status == 'hospital_rejected';
  bool get isPaid => status == 'paid' || status == 'completed';
  bool get isPending => status == 'submitted' ||
      status == 'pending_hospital_verification' ||
      status == 'pending_insurance_review' ||
      status == 'additional_documents_required';
  bool get needsAdditionalDocs => status == 'additional_documents_required';

  /// Returns approvedAmount if available, otherwise the original claimAmount.
  double get totalAmount => approvedAmount ?? claimAmount;
}
