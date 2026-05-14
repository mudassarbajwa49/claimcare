// lib/screens/insurance/insurance_reports_screen.dart
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class InsuranceReportsScreen extends StatelessWidget {
  const InsuranceReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Insurance Reports'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart, size: 100, color: AppColors.primary.withValues(alpha: 0.5)),
            const SizedBox(height: 20),
            const Text(
              'Insurance Analytics',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Detailed financial reports will be available soon.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
