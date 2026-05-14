// lib/models/activity_log_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityLogModel {
  final String id;
  final String userId;
  final String userRole;
  final String action;
  final String description;
  final String? relatedClaimId;
  final DateTime? createdAt;

  ActivityLogModel({
    required this.id,
    required this.userId,
    required this.userRole,
    required this.action,
    required this.description,
    this.relatedClaimId,
    this.createdAt,
  });

  factory ActivityLogModel.fromMap(Map<String, dynamic> map, String id) {
    return ActivityLogModel(
      id: id,
      userId: map['userId'] ?? '',
      userRole: map['userRole'] ?? '',
      action: map['action'] ?? '',
      description: map['description'] ?? '',
      relatedClaimId: map['relatedClaimId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userRole': userRole,
      'action': action,
      'description': description,
      'relatedClaimId': relatedClaimId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
