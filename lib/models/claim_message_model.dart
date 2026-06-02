// lib/models/claim_message_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single message in a claim's conversation thread.
/// Stored in the `claimMessages` Firestore collection.
class ClaimMessageModel {
  final String id;

  /// Firestore document ID of the related claim
  final String claimDocId;

  /// Human-readable claim reference (e.g. CLM-20240601-001)
  final String claimRef;

  final String senderId;
  final String senderName;

  /// 'patient' | 'hospital' | 'insurance'
  final String senderRole;

  final String text;
  final DateTime? createdAt;

  const ClaimMessageModel({
    required this.id,
    required this.claimDocId,
    required this.claimRef,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.text,
    this.createdAt,
  });

  factory ClaimMessageModel.fromMap(Map<String, dynamic> map, String id) {
    return ClaimMessageModel(
      id: id,
      claimDocId: map['claimDocId'] as String? ?? '',
      claimRef: map['claimRef'] as String? ?? '',
      senderId: map['senderId'] as String? ?? '',
      senderName: map['senderName'] as String? ?? '',
      senderRole: map['senderRole'] as String? ?? '',
      text: map['text'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'claimDocId': claimDocId,
        'claimRef': claimRef,
        'senderId': senderId,
        'senderName': senderName,
        'senderRole': senderRole,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      };

  /// Display label shown next to each message bubble.
  String get roleLabel {
    switch (senderRole) {
      case 'patient':
        return 'Patient';
      case 'hospital':
        return 'Hospital';
      case 'insurance':
        return 'Insurance';
      default:
        return senderRole;
    }
  }
}
