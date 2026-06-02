// lib/services/claim_message_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/claim_message_model.dart';
import 'notification_service.dart';

/// Handles Firestore reads/writes for claim-specific messaging.
class ClaimMessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  /// Send a new message inside a specific claim.
  /// Also triggers notifications to the other parties involved.
  Future<void> sendMessage({
    required String claimDocId,
    required String claimRef,
    required String senderId,
    required String senderName,
    required String senderRole,
    required String text,
    required String patientUserId,
    String? assignedHospitalUserId,
    String? assignedInsuranceUserId,
  }) async {
    try {
      // 1. Write the message to Firestore
      final msg = ClaimMessageModel(
        id: '', // Firestore auto-generates
        claimDocId: claimDocId,
        claimRef: claimRef,
        senderId: senderId,
        senderName: senderName,
        senderRole: senderRole,
        text: text,
      );

      await _firestore.collection('claimMessages').add(msg.toMap());

      // 2. Send notifications to OTHER parties
      final title = 'New Message: $claimRef';
      final notificationMsg = '$senderName ($senderRole) sent a message: $text';

      // If sender is NOT patient, notify patient
      if (senderId != patientUserId) {
        await _notificationService.createNotification(
          userId: patientUserId,
          title: title,
          message: notificationMsg,
          type: 'new_message',
          relatedClaimId: claimDocId,
        );
      }

      // If sender is NOT hospital AND there is an assigned hospital user, notify them
      if (assignedHospitalUserId != null && senderId != assignedHospitalUserId) {
        await _notificationService.createNotification(
          userId: assignedHospitalUserId,
          title: title,
          message: notificationMsg,
          type: 'new_message',
          relatedClaimId: claimDocId,
        );
      }

      // If sender is NOT insurance AND there is an assigned insurance user, notify them
      if (assignedInsuranceUserId != null && senderId != assignedInsuranceUserId) {
        await _notificationService.createNotification(
          userId: assignedInsuranceUserId,
          title: title,
          message: notificationMsg,
          type: 'new_message',
          relatedClaimId: claimDocId,
        );
      }
    } catch (e) {
      print('Error sending message: $e');
      // Silent fail — in production, log this properly
    }
  }

  /// Get a real-time stream of messages for a specific claim.
  Stream<List<ClaimMessageModel>> getMessagesStream(String claimDocId) {
    return _firestore
        .collection('claimMessages')
        .where('claimDocId', isEqualTo: claimDocId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ClaimMessageModel.fromMap(d.data(), d.id)).toList());
  }
}
