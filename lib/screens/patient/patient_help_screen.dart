// lib/screens/patient/patient_help_screen.dart
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PatientHelpScreen extends StatelessWidget {
  const PatientHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _HelpItem(title: 'How to submit a claim?', description: 'Click the + button on your dashboard. Fill out the details such as policy number, hospital, and diagnosis. Make sure to attach the required PDF documents like invoices or prescriptions before submitting.'),
          _HelpItem(title: 'What happens after submission?', description: 'Once submitted, your claim is sent to the hospital for verification. If verified, it goes to the insurance staff for approval.'),
          _HelpItem(title: 'Why was my claim rejected?', description: 'Claims can be rejected by the hospital (if details mismatch) or by insurance (if not covered under policy). Check the claim details page for specific rejection reasons.'),
        ],
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  final String title;
  final String description;

  const _HelpItem({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(description, style: const TextStyle(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
