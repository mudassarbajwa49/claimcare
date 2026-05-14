// lib/core/utils/file_picker_helper.dart
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class FilePickerHelper {
  static final _imagePicker = ImagePicker();

  static Future<File?> pickImageFromGallery() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  static Future<File?> pickImageFromCamera() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  static Future<File?> pickPdfFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return null;
    final path = result.files.single.path;
    if (path == null) return null;
    return File(path);
  }

  /// Pick any supported file (PDF, JPG, JPEG, PNG)
  static Future<Map<String, dynamic>?> pickAnyFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final path = file.path;
    if (path == null) return null;
    return {
      'file': File(path),
      'name': file.name,
      'extension': file.extension?.toLowerCase() ?? '',
      'sizeBytes': file.size,
    };
  }

  static String getFileName(String path) {
    return path.split(Platform.pathSeparator).last;
  }

  static bool isPdf(String path) {
    return path.toLowerCase().endsWith('.pdf');
  }

  static bool isImage(String path) {
    final ext = path.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png'].contains(ext);
  }

  static bool isSupportedFile(String path) {
    return isPdf(path) || isImage(path);
  }

  static double getSizeInKB(int bytes) => bytes / 1024;
  static double getSizeInMB(int bytes) => bytes / (1024 * 1024);
}
