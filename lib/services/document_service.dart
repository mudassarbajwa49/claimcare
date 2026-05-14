// lib/services/document_service.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/document_model.dart';
import '../core/utils/base64_image_helper.dart';
import 'dart:convert';

class DocumentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Upload a document (image or PDF → Base64)
  Future<Map<String, dynamic>> uploadDocument({
    required File file,
    required String claimId,
    required String uploadedByUserId,
    required String uploadedByRole,
    required String documentType,
    required String fileName,
    required String fileExtension,
  }) async {
    try {
      if (fileExtension == 'pdf') {
        // PDF → Base64
        final bytes = await file.readAsBytes();
        final sizeKB = bytes.length / 1024;
        
        // Base64 encoding increases size by ~33%. To stay under 1MB Firestore limit, 
        // we restrict the raw PDF size to ~700KB.
        if (sizeKB > 700) {
          return {'success': false, 'message': 'PDF is too large. Max size is 700KB for direct database storage.'};
        }

        final base64String = base64Encode(bytes);

        final docData = {
          'claimId': claimId,
          'uploadedByUserId': uploadedByUserId,
          'uploadedByRole': uploadedByRole,
          'documentType': documentType,
          'fileName': fileName,
          'fileType': 'pdf',
          'fileExtension': 'pdf',
          'fileBase64': base64String,
          'fileUrl': null,
          'fileSize': bytes.length,
          'uploadedAt': FieldValue.serverTimestamp(),
        };

        final ref = await _firestore.collection('claimDocuments').add(docData);
        return {'success': true, 'documentId': ref.id};
      } else {
        // Image → Base64
        final result = await Base64ImageHelper.processImageToBase64(file);
        if (result == null) {
          return {'success': false, 'message': 'Failed to process image.'};
        }
        if (result.containsKey('error')) {
          return {'success': false, 'message': result['error']};
        }

        final docData = {
          'claimId': claimId,
          'uploadedByUserId': uploadedByUserId,
          'uploadedByRole': uploadedByRole,
          'documentType': documentType,
          'fileName': fileName,
          'fileType': 'image',
          'fileExtension': result['fileExtension'] ?? fileExtension,
          'fileBase64': result['base64'],
          'fileUrl': null,
          'fileSize': (result['sizeKB'] as int) * 1024,
          'uploadedAt': FieldValue.serverTimestamp(),
        };

        final ref = await _firestore.collection('claimDocuments').add(docData);
        return {'success': true, 'documentId': ref.id};
      }
    } catch (e) {
      return {'success': false, 'message': 'Upload failed: $e'};
    }
  }

  /// Get documents for a claim
  Future<List<DocumentModel>> getClaimDocuments(String claimId) async {
    final snap = await _firestore
        .collection('claimDocuments')
        .where('claimId', isEqualTo: claimId)
        .get();
    final list = snap.docs.map((d) => DocumentModel.fromMap(d.data(), d.id)).toList();
    list.sort((a, b) => (a.uploadedAt ?? DateTime(0)).compareTo(b.uploadedAt ?? DateTime(0)));
    return list;
  }

  /// Stream documents for a claim
  Stream<List<DocumentModel>> getClaimDocumentsStream(String claimId) {
    return _firestore
        .collection('claimDocuments')
        .where('claimId', isEqualTo: claimId)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => DocumentModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (a.uploadedAt ?? DateTime(0)).compareTo(b.uploadedAt ?? DateTime(0)));
      return list;
    });
  }
}
