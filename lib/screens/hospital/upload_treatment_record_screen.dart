// lib/screens/hospital/upload_treatment_record_screen.dart
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class UploadTreatmentRecordScreen extends StatelessWidget {
  const UploadTreatmentRecordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Upload Records'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.upload_file, size: 80, color: AppColors.primary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            const Text(
              'Upload Medical Records',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'This feature allows hospitals to proactively upload patient treatment records. It will be enabled in a future update once storage quotas are approved.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
