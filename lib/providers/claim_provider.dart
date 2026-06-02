// lib/providers/claim_provider.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/claim_model.dart';
import '../models/document_model.dart';
import '../models/fraud_risk_model.dart';
import '../services/claim_service.dart';
import '../services/document_service.dart';
import '../services/notification_service.dart';
import '../services/activity_log_service.dart';
import '../services/fraud_detection_service.dart';
import '../core/constants/app_status.dart';

class ClaimProvider extends ChangeNotifier {
  final ClaimService _claimService = ClaimService();
  final DocumentService _documentService = DocumentService();
  final NotificationService _notificationService = NotificationService();
  final ActivityLogService _activityLogService = ActivityLogService();
  final FraudDetectionService _fraudService = FraudDetectionService();

  final List<ClaimModel> _claims = [];
  ClaimModel? _selectedClaim;
  List<DocumentModel> _selectedClaimDocs = [];
  bool _isLoading = false;
  bool _isFraudChecking = false;
  String? _error;
  Map<String, int> _stats = {};
  FraudRiskModel? _lastFraudResult;

  List<ClaimModel> get claims => _claims;
  ClaimModel? get selectedClaim => _selectedClaim;
  List<DocumentModel> get selectedClaimDocs => _selectedClaimDocs;
  bool get isLoading => _isLoading;
  bool get isFraudChecking => _isFraudChecking;
  String? get error => _error;
  Map<String, int> get stats => _stats;
  FraudRiskModel? get lastFraudResult => _lastFraudResult;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  Stream<List<ClaimModel>> getPatientClaimsStream(String uid) =>
      _claimService.getPatientClaimsStream(uid);

  Stream<List<ClaimModel>> getHospitalClaimsStream(String uid) =>
      _claimService.getHospitalClaimsStream(uid);

  Stream<List<ClaimModel>> getInsuranceClaimsStream() =>
      _claimService.getInsuranceClaimsStream();

  Stream<List<ClaimModel>> getAllClaimsStream() =>
      _claimService.getAllClaimsStream();

  Stream<ClaimModel?> getClaimStream(String docId) =>
      _claimService.getClaimStream(docId);

  Stream<List<DocumentModel>> getClaimDocumentsStream(String claimId) =>
      _documentService.getClaimDocumentsStream(claimId);

  Future<void> loadClaimDocuments(String claimId) async {
    _selectedClaimDocs = await _documentService.getClaimDocuments(claimId);
    notifyListeners();
  }

  Future<Map<String, int>> loadPatientStats(String uid) async {
    _stats = await _claimService.getPatientStats(uid);
    notifyListeners();
    return _stats;
  }

  Future<Map<String, int>> loadAdminStats() async {
    _stats = await _claimService.getAdminStats();
    notifyListeners();
    return _stats;
  }

  Future<Map<String, dynamic>> submitClaim({
    required Map<String, dynamic> claimData,
    required String patientUserId,
    required String patientName,
    File? file,
    String? fileName,
    String? fileExtension,
  }) async {
    _setLoading(true);
    final result = await _claimService.submitClaim(claimData);
    if (result['success'] == true) {
      
      if (file != null && fileName != null && fileExtension != null) {
        final docResult = await _documentService.uploadDocument(
          file: file,
          claimId: result['claimDocId'],
          uploadedByUserId: patientUserId,
          uploadedByRole: UserRole.patient,
          documentType: 'invoice_prescription',
          fileName: fileName,
          fileExtension: fileExtension,
        );
        if (docResult['success'] != true) {
          debugPrint('Failed to upload document: ${docResult['message']}');
        }
      }

      await _notificationService.createNotification(
        userId: patientUserId,
        title: 'Claim Submitted',
        message: 'Your claim ${result['claimId']} has been submitted and is pending hospital verification.',
        type: NotificationType.claimSubmitted,
        relatedClaimId: result['claimDocId'],
      );
      await _activityLogService.log(
        userId: patientUserId,
        userRole: UserRole.patient,
        action: ActivityAction.claimSubmitted,
        description: 'Patient $patientName submitted claim ${result['claimId']}',
        relatedClaimId: result['claimDocId'],
      );

      // Refresh the stats so the dashboard cards update immediately
      await loadPatientStats(patientUserId);
    }
    _setLoading(false);
    return result;
  }

  Future<void> hospitalVerify({
    required String docId,
    required String claimId,
    required String hospitalUserId,
    required String patientUserId,
    required String remarks,
  }) async {
    _setLoading(true);
    await _claimService.hospitalVerifyClaim(
      docId: docId,
      hospitalUserId: hospitalUserId,
      remarks: remarks,
    );
    await _notificationService.createNotification(
      userId: patientUserId,
      title: 'Claim Verified by Hospital',
      message: 'Your claim $claimId has been verified by the hospital. It is now pending insurance review.',
      type: NotificationType.claimVerified,
      relatedClaimId: docId,
    );
    await _activityLogService.log(
      userId: hospitalUserId,
      userRole: UserRole.hospital,
      action: ActivityAction.hospitalVerifiedClaim,
      description: 'Hospital verified claim $claimId',
      relatedClaimId: docId,
    );
    _setLoading(false);
  }

  Future<void> hospitalReject({
    required String docId,
    required String claimId,
    required String hospitalUserId,
    required String patientUserId,
    required String reason,
  }) async {
    _setLoading(true);
    await _claimService.hospitalRejectClaim(
      docId: docId,
      hospitalUserId: hospitalUserId,
      reason: reason,
    );
    await _notificationService.createNotification(
      userId: patientUserId,
      title: 'Claim Rejected by Hospital',
      message: 'Your claim $claimId has been rejected by the hospital. Reason: $reason',
      type: NotificationType.claimRejectedHospital,
      relatedClaimId: docId,
    );
    await _activityLogService.log(
      userId: hospitalUserId,
      userRole: UserRole.hospital,
      action: ActivityAction.hospitalRejectedClaim,
      description: 'Hospital rejected claim $claimId. Reason: $reason',
      relatedClaimId: docId,
    );
    _setLoading(false);
  }

  Future<void> insuranceApprove({
    required String docId,
    required String claimId,
    required String insuranceUserId,
    required String patientUserId,
    required double approvedAmount,
    required String remarks,
  }) async {
    _setLoading(true);
    await _claimService.insuranceApproveClaim(
      docId: docId,
      insuranceUserId: insuranceUserId,
      approvedAmount: approvedAmount,
      remarks: remarks,
    );
    await _notificationService.createNotification(
      userId: patientUserId,
      title: 'Claim Approved!',
      message: 'Your claim $claimId has been approved. Approved amount: PKR $approvedAmount.',
      type: NotificationType.claimApproved,
      relatedClaimId: docId,
    );
    await _activityLogService.log(
      userId: insuranceUserId,
      userRole: UserRole.insurance,
      action: ActivityAction.insuranceApprovedClaim,
      description: 'Insurance approved claim $claimId for PKR $approvedAmount',
      relatedClaimId: docId,
    );
    _setLoading(false);
  }

  Future<void> insuranceReject({
    required String docId,
    required String claimId,
    required String insuranceUserId,
    required String patientUserId,
    required String reason,
    String? remarks,
  }) async {
    _setLoading(true);
    await _claimService.insuranceRejectClaim(
      docId: docId,
      insuranceUserId: insuranceUserId,
      reason: reason,
      remarks: remarks,
    );
    await _notificationService.createNotification(
      userId: patientUserId,
      title: 'Claim Rejected',
      message: 'Your claim $claimId has been rejected. Reason: $reason',
      type: NotificationType.claimRejectedInsurance,
      relatedClaimId: docId,
    );
    await _activityLogService.log(
      userId: insuranceUserId,
      userRole: UserRole.insurance,
      action: ActivityAction.insuranceRejectedClaim,
      description: 'Insurance rejected claim $claimId. Reason: $reason',
      relatedClaimId: docId,
    );
    _setLoading(false);
  }

  Future<void> requestAdditionalDocs({
    required String docId,
    required String claimId,
    required String insuranceUserId,
    required String patientUserId,
    required String message,
  }) async {
    _setLoading(true);
    await _claimService.requestAdditionalDocuments(
      docId: docId,
      insuranceUserId: insuranceUserId,
      message: message,
    );
    await _notificationService.createNotification(
      userId: patientUserId,
      title: 'Additional Documents Required',
      message: 'Your claim $claimId requires additional documents. $message',
      type: NotificationType.additionalDocsRequired,
      relatedClaimId: docId,
    );
    await _activityLogService.log(
      userId: insuranceUserId,
      userRole: UserRole.insurance,
      action: ActivityAction.insuranceRequestedDocuments,
      description: 'Insurance requested additional documents for claim $claimId',
      relatedClaimId: docId,
    );
    _setLoading(false);
  }

  Future<void> markPaymentProcessing({
    required String docId,
    required String claimId,
    required String insuranceUserId,
    required String patientUserId,
    String? remarks,
  }) async {
    _setLoading(true);
    await _claimService.markPaymentProcessing(
      docId: docId,
      insuranceUserId: insuranceUserId,
      remarks: remarks,
    );
    await _notificationService.createNotification(
      userId: patientUserId,
      title: 'Payment Processing',
      message: 'Payment for your claim $claimId is now being processed.',
      type: NotificationType.paymentProcessing,
      relatedClaimId: docId,
    );
    _setLoading(false);
  }

  Future<void> markPaid({
    required String docId,
    required String claimId,
    required String insuranceUserId,
    required String patientUserId,
  }) async {
    _setLoading(true);
    await _claimService.markAsPaid(docId: docId, insuranceUserId: insuranceUserId);
    await _notificationService.createNotification(
      userId: patientUserId,
      title: 'Payment Completed!',
      message: 'Payment for your claim $claimId has been marked as paid.',
      type: NotificationType.paymentPaid,
      relatedClaimId: docId,
    );
    await _activityLogService.log(
      userId: insuranceUserId,
      userRole: UserRole.insurance,
      action: ActivityAction.paymentProcessed,
      description: 'Payment processed for claim $claimId',
      relatedClaimId: docId,
    );
    _setLoading(false);
  }

  // ─── Fraud Detection ────────────────────────────────────────────────────────

  /// Runs a full hybrid fraud check on the given claim.
  /// Updates [_lastFraudResult] and [_isFraudChecking] state.
  Future<FraudRiskModel> runFraudCheck(ClaimModel claim) async {
    _isFraudChecking = true;
    _lastFraudResult = null;
    notifyListeners();

    final result = await _fraudService.runFraudCheck(claim);
    _lastFraudResult = result;
    _isFraudChecking = false;
    notifyListeners();
    return result;
  }
}
