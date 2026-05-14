// lib/models/document_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class DocumentModel {
  final String id;
  final String claimId;
  final String uploadedByUserId;
  final String uploadedByRole;
  final String documentType;
  final String fileName;
  final String fileType; // 'image' or 'pdf'
  final String fileExtension;
  final String? fileBase64; // For images
  final String? fileUrl;    // For PDFs
  final int? fileSize;
  final DateTime? uploadedAt;

  DocumentModel({
    required this.id,
    required this.claimId,
    required this.uploadedByUserId,
    required this.uploadedByRole,
    required this.documentType,
    required this.fileName,
    required this.fileType,
    required this.fileExtension,
    this.fileBase64,
    this.fileUrl,
    this.fileSize,
    this.uploadedAt,
  });

  factory DocumentModel.fromMap(Map<String, dynamic> map, String id) {
    return DocumentModel(
      id: id,
      claimId: map['claimId'] ?? '',
      uploadedByUserId: map['uploadedByUserId'] ?? '',
      uploadedByRole: map['uploadedByRole'] ?? '',
      documentType: map['documentType'] ?? '',
      fileName: map['fileName'] ?? '',
      fileType: map['fileType'] ?? '',
      fileExtension: map['fileExtension'] ?? '',
      fileBase64: map['fileBase64'],
      fileUrl: map['fileUrl'],
      fileSize: map['fileSize'],
      uploadedAt: (map['uploadedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'claimId': claimId,
      'uploadedByUserId': uploadedByUserId,
      'uploadedByRole': uploadedByRole,
      'documentType': documentType,
      'fileName': fileName,
      'fileType': fileType,
      'fileExtension': fileExtension,
      'fileBase64': fileBase64,
      'fileUrl': fileUrl,
      'fileSize': fileSize,
      'uploadedAt': FieldValue.serverTimestamp(),
    };
  }

  bool get isImage => fileType == 'image';
  bool get isPdf => fileType == 'pdf';

  String get fileSizeDisplay {
    if (fileSize == null) return '';
    if (fileSize! > 1024 * 1024) {
      return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(fileSize! / 1024).toStringAsFixed(0)} KB';
  }
}
