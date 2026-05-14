// lib/services/activity_log_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/activity_log_model.dart';

class ActivityLogService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> log({
    required String userId,
    required String userRole,
    required String action,
    required String description,
    String? relatedClaimId,
  }) async {
    try {
      await _firestore.collection('activityLogs').add({
        'userId': userId,
        'userRole': userRole,
        'action': action,
        'description': description,
        'relatedClaimId': relatedClaimId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Silently fail — don't break app flow for logging errors
    }
  }

  Stream<List<ActivityLogModel>> getLogsStream({int limit = 50}) {
    return _firestore
        .collection('activityLogs')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ActivityLogModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<List<ActivityLogModel>> getLogs({int limit = 50}) async {
    final snap = await _firestore
        .collection('activityLogs')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ActivityLogModel.fromMap(d.data(), d.id)).toList();
  }
}
