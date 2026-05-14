// lib/models/report_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String generatedBy;
  final String reportType;
  final String? dateRangeStart;
  final String? dateRangeEnd;
  final int totalClaims;
  final int approvedClaims;
  final int rejectedClaims;
  final int pendingClaims;
  final int paidClaims;
  final double totalClaimAmount;
  final double totalApprovedAmount;
  final DateTime? createdAt;

  ReportModel({
    required this.id,
    required this.generatedBy,
    required this.reportType,
    this.dateRangeStart,
    this.dateRangeEnd,
    required this.totalClaims,
    required this.approvedClaims,
    required this.rejectedClaims,
    required this.pendingClaims,
    required this.paidClaims,
    required this.totalClaimAmount,
    required this.totalApprovedAmount,
    this.createdAt,
  });

  factory ReportModel.fromMap(Map<String, dynamic> map, String id) {
    return ReportModel(
      id: id,
      generatedBy: map['generatedBy'] ?? '',
      reportType: map['reportType'] ?? '',
      dateRangeStart: map['dateRangeStart'],
      dateRangeEnd: map['dateRangeEnd'],
      totalClaims: map['totalClaims'] ?? 0,
      approvedClaims: map['approvedClaims'] ?? 0,
      rejectedClaims: map['rejectedClaims'] ?? 0,
      pendingClaims: map['pendingClaims'] ?? 0,
      paidClaims: map['paidClaims'] ?? 0,
      totalClaimAmount: (map['totalClaimAmount'] as num?)?.toDouble() ?? 0.0,
      totalApprovedAmount: (map['totalApprovedAmount'] as num?)?.toDouble() ?? 0.0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'generatedBy': generatedBy,
      'reportType': reportType,
      'dateRangeStart': dateRangeStart,
      'dateRangeEnd': dateRangeEnd,
      'totalClaims': totalClaims,
      'approvedClaims': approvedClaims,
      'rejectedClaims': rejectedClaims,
      'pendingClaims': pendingClaims,
      'paidClaims': paidClaims,
      'totalClaimAmount': totalClaimAmount,
      'totalApprovedAmount': totalApprovedAmount,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
