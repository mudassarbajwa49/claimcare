// lib/core/utils/base64_image_helper.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';

class Base64ImageHelper {
  static const int _maxProfileSizeKB = 300;
  static const int _maxDocumentSizeKB = 650;
  static const int _profileMaxDimension = 500;
  static const int _docMaxDimension = 1000;

  /// Converts an image file to a compressed Base64 string.
  /// Returns null if the file is too large or invalid.
  static Future<Map<String, dynamic>?> processImageToBase64(
    File imageFile, {
    bool isProfile = false,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final originalSizeKB = bytes.length / 1024;

      // Decode image
      img.Image? decoded = img.decodeImage(bytes);
      if (decoded == null) return null;

      // Resize if too large
      final maxDim = isProfile ? _profileMaxDimension : _docMaxDimension;
      if (decoded.width > maxDim || decoded.height > maxDim) {
        decoded = img.copyResize(
          decoded,
          width: decoded.width > decoded.height ? maxDim : null,
          height: decoded.height >= decoded.width ? maxDim : null,
        );
      }

      // Compress as JPEG
      final compressed = img.encodeJpg(decoded, quality: isProfile ? 75 : 80);
      final compressedSizeKB = compressed.length / 1024;
      final maxSizeKB = isProfile ? _maxProfileSizeKB : _maxDocumentSizeKB;

      if (compressedSizeKB > maxSizeKB) {
        return {'error': 'Image is too large. Please upload a smaller image.'};
      }

      final base64String = base64Encode(compressed);
      return {
        'base64': base64String,
        'sizeKB': compressedSizeKB.round(),
        'originalSizeKB': originalSizeKB.round(),
        'fileExtension': 'jpg',
        'fileType': 'image',
      };
    } catch (e) {
      return {'error': 'Failed to process image: $e'};
    }
  }

  /// Decodes a Base64 string back to image bytes.
  static Uint8List? decodeBase64(String? base64String) {
    if (base64String == null || base64String.isEmpty) return null;
    try {
      return base64Decode(base64String);
    } catch (_) {
      return null;
    }
  }

  /// Returns an Image widget from a Base64 string.
  static Widget imageFromBase64(
    String? base64String, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
  }) {
    final bytes = decodeBase64(base64String);
    if (bytes == null) {
      return placeholder ??
          Container(
            width: width,
            height: height,
            color: Colors.grey[200],
            child: const Icon(Icons.image, color: Colors.grey),
          );
    }
    return Image.memory(
      bytes,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) =>
          placeholder ??
          Container(
            width: width,
            height: height,
            color: Colors.grey[200],
            child: const Icon(Icons.broken_image, color: Colors.grey),
          ),
    );
  }

  /// Validate image file extension
  static bool isValidImageExtension(String path) {
    final ext = path.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png'].contains(ext);
  }

  /// Get file extension from path
  static String getExtension(String path) {
    return path.toLowerCase().split('.').last;
  }
}
