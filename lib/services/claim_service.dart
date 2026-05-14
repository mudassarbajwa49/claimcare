// lib/services/claim_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/claim_model.dart';
import '../core/constants/app_status.dart';

class ClaimService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  /// Generate a unique readable claim ID like CLM-2026-AB3X
  String generateClaimId() {
    final year = DateTime.now().year.toString();
    final rand = _uuid.v4().substring(0, 4).toUpperCase();
    return 'CLM-$year-$rand';
  }

  /// Submit a new claim
  Future<Map<String, dynamic>> submitClaim(Map<String, dynamic> data) async {
    try {
      final claimId = generateClaimId();
      data['claimId'] = claimId;
      data['status'] = ClaimStatus.pendingHospitalVerification;
      data['hospitalVerificationStatus'] = HospitalVerificationStatus.pending;
      data['insuranceReviewStatus'] = InsuranceReviewStatus.pending;
      data['paymentStatus'] = PaymentStatus.pending;
      data['submittedAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();

      final ref = await _firestore.collection('claims').add(data);
      return {'success': true, 'claimDocId': ref.id, 'claimId': claimId};
    } catch (e) {
      return {'success': false, 'message': 'Claim submission failed: $e'};
    }
  }

  /// Get claims stream for a patient
  Stream<List<ClaimModel>> getPatientClaimsStream(String patientUserId) {
    return _firestore
        .collection('claims')
        .where('patientUserId', isEqualTo: patientUserId)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => ClaimModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.submittedAt ?? DateTime(0)).compareTo(a.submittedAt ?? DateTime(0)));
      return list;
    });
  }

  Stream<List<ClaimModel>> getHospitalClaimsStream(String hospitalUserId) {
    return _firestore
        .collection('claims')
        .where('status', whereIn: [
          ClaimStatus.pendingHospitalVerification,
          ClaimStatus.hospitalVerified,
          ClaimStatus.hospitalRejected,
          ClaimStatus.pendingInsuranceReview,
          ClaimStatus.approved,
          ClaimStatus.paid,
          ClaimStatus.rejected,
        ])
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => ClaimModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.submittedAt ?? DateTime(0)).compareTo(a.submittedAt ?? DateTime(0)));
      return list;
    });
  }

  /// Get claims pending hospital verification (all)
  Stream<List<ClaimModel>> getPendingHospitalVerificationStream() {
    return _firestore
        .collection('claims')
        .where('status', isEqualTo: ClaimStatus.pendingHospitalVerification)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => ClaimModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.submittedAt ?? DateTime(0)).compareTo(a.submittedAt ?? DateTime(0)));
      return list;
    });
  }

  /// Get claims for insurance review
  Stream<List<ClaimModel>> getInsuranceClaimsStream() {
    return _firestore
        .collection('claims')
        .where('status', whereIn: [
          ClaimStatus.pendingInsuranceReview,
          ClaimStatus.additionalDocumentsRequired,
          ClaimStatus.approved,
          ClaimStatus.rejected,
          ClaimStatus.paymentProcessing,
          ClaimStatus.paid,
          ClaimStatus.completed,
        ])
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => ClaimModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.submittedAt ?? DateTime(0)).compareTo(a.submittedAt ?? DateTime(0)));
      return list;
    });
  }

  /// Get all claims (admin)
  Stream<List<ClaimModel>> getAllClaimsStream({int limit = 50}) {
    return _firestore
        .collection('claims')
        .limit(limit)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => ClaimModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.submittedAt ?? DateTime(0)).compareTo(a.submittedAt ?? DateTime(0)));
      return list;
    });
  }

  /// Get single claim by document ID
  Future<ClaimModel?> getClaimById(String docId) async {
    final doc = await _firestore.collection('claims').doc(docId).get();
    if (!doc.exists) return null;
    return ClaimModel.fromMap(doc.data()!, doc.id);
  }

  /// Stream single claim
  Stream<ClaimModel?> getClaimStream(String docId) {
    return _firestore
        .collection('claims')
        .doc(docId)
        .snapshots()
        .map((d) => d.exists ? ClaimModel.fromMap(d.data()!, d.id) : null);
  }

  /// Update claim status
  Future<void> updateClaimStatus(
    String docId,
    String status,
    Map<String, dynamic> extraFields,
  ) async {
    final data = {
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
      ...extraFields,
    };
    await _firestore.collection('claims').doc(docId).update(data);
  }

  /// Hospital: verify claim
  Future<void> hospitalVerifyClaim({
    required String docId,
    required String hospitalUserId,
    required String remarks,
  }) async {
    await updateClaimStatus(docId, ClaimStatus.pendingInsuranceReview, {
      'hospitalVerificationStatus': HospitalVerificationStatus.verified,
      'hospitalRemarks': remarks,
      'verifiedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': hospitalUserId,
    });
  }

  /// Hospital: reject claim
  Future<void> hospitalRejectClaim({
    required String docId,
    required String hospitalUserId,
    required String reason,
  }) async {
    await updateClaimStatus(docId, ClaimStatus.hospitalRejected, {
      'hospitalVerificationStatus': HospitalVerificationStatus.rejected,
      'rejectionReason': reason,
      'hospitalRemarks': reason,
      'rejectedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': hospitalUserId,
    });
  }

  /// Insurance: approve claim
  Future<void> insuranceApproveClaim({
    required String docId,
    required String insuranceUserId,
    required double approvedAmount,
    required String remarks,
  }) async {
    await updateClaimStatus(docId, ClaimStatus.approved, {
      'insuranceReviewStatus': InsuranceReviewStatus.approved,
      'approvedAmount': approvedAmount,
      'insuranceRemarks': remarks,
      'approvedAt': FieldValue.serverTimestamp(),
      'reviewedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': insuranceUserId,
    });
  }

  /// Insurance: reject claim
  Future<void> insuranceRejectClaim({
    required String docId,
    required String insuranceUserId,
    required String reason,
    String? remarks,
  }) async {
    await updateClaimStatus(docId, ClaimStatus.rejected, {
      'insuranceReviewStatus': InsuranceReviewStatus.rejected,
      'rejectionReason': reason,
      'insuranceRemarks': remarks ?? reason,
      'rejectedAt': FieldValue.serverTimestamp(),
      'reviewedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': insuranceUserId,
    });
  }

  /// Insurance: request additional documents
  Future<void> requestAdditionalDocuments({
    required String docId,
    required String insuranceUserId,
    required String message,
  }) async {
    await updateClaimStatus(docId, ClaimStatus.additionalDocumentsRequired, {
      'insuranceReviewStatus': InsuranceReviewStatus.additionalRequired,
      'insuranceRemarks': message,
      'reviewedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': insuranceUserId,
    });
  }

  /// Insurance: mark payment processing
  Future<void> markPaymentProcessing({
    required String docId,
    required String insuranceUserId,
    String? remarks,
  }) async {
    await updateClaimStatus(docId, ClaimStatus.paymentProcessing, {
      'paymentStatus': PaymentStatus.processing,
      'insuranceRemarks': remarks,
      'lastUpdatedBy': insuranceUserId,
    });
  }

  /// Insurance: mark as paid
  Future<void> markAsPaid({
    required String docId,
    required String insuranceUserId,
  }) async {
    await updateClaimStatus(docId, ClaimStatus.paid, {
      'paymentStatus': PaymentStatus.paid,
      'paidAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': insuranceUserId,
    });
  }

  /// Get dashboard stats for admin
  Future<Map<String, int>> getAdminStats() async {
    try {
      final snap = await _firestore.collection('claims').get();
      final claims = snap.docs.map((d) => d.data()).toList();
      int pending = 0, approved = 0, rejected = 0, paid = 0;
      for (final c in claims) {
        final s = c['status'] as String? ?? '';
        if (s == ClaimStatus.approved) {
          approved++;
        } else if (s == ClaimStatus.rejected || s == ClaimStatus.hospitalRejected) {
          rejected++;
        } else if (s == ClaimStatus.paid || s == ClaimStatus.completed) {
          paid++;
        } else {
          pending++;
        }
      }
      return {
        'total': claims.length,
        'pending': pending,
        'approved': approved,
        'rejected': rejected,
        'paid': paid,
      };
    } catch (_) {
      return {'total': 0, 'pending': 0, 'approved': 0, 'rejected': 0, 'paid': 0};
    }
  }

  /// Get patient claim stats
  Future<Map<String, int>> getPatientStats(String patientUserId) async {
    try {
      final snap = await _firestore
          .collection('claims')
          .where('patientUserId', isEqualTo: patientUserId)
          .get();
      final claims = snap.docs.map((d) => d.data()).toList();
      int pending = 0, approved = 0, rejected = 0, paid = 0;
      for (final c in claims) {
        final s = c['status'] as String? ?? '';
        if (s == ClaimStatus.approved) {
          approved++;
        } else if (s == ClaimStatus.rejected || s == ClaimStatus.hospitalRejected) {
          rejected++;
        } else if (s == ClaimStatus.paid || s == ClaimStatus.completed) {
          paid++;
        } else {
          pending++;
        }
      }
      return {
        'total': claims.length,
        'pending': pending,
        'approved': approved,
        'rejected': rejected,
        'paid': paid,
      };
    } catch (_) {
      return {'total': 0, 'pending': 0, 'approved': 0, 'rejected': 0, 'paid': 0};
    }
  }
}
