// lib/services/storage_service.dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
// Removed path import

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload a PDF file to Firebase Storage
  Future<Map<String, dynamic>> uploadPdf({
    required File file,
    required String claimId,
    required String fileName,
  }) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeName = '${timestamp}_$fileName';
      final ref = _storage.ref().child('claims/$claimId/pdfs/$safeName');

      final uploadTask = ref.putFile(
        file,
        SettableMetadata(contentType: 'application/pdf'),
      );

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      return {
        'success': true,
        'url': downloadUrl,
        'fileName': safeName,
        'storagePath': 'claims/$claimId/pdfs/$safeName',
        'sizeBytes': file.lengthSync(),
      };
    } on FirebaseException catch (e) {
      return {'success': false, 'message': 'Upload failed: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Upload failed: $e'};
    }
  }

  /// Delete a PDF from Firebase Storage by storage path
  Future<void> deletePdf(String storagePath) async {
    try {
      await _storage.ref(storagePath).delete();
    } catch (_) {
      // Silent fail if file doesn't exist
    }
  }

  /// Get download URL for a storage path
  Future<String?> getDownloadUrl(String storagePath) async {
    try {
      return await _storage.ref(storagePath).getDownloadURL();
    } catch (_) {
      return null;
    }
  }
}
