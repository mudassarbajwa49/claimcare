// lib/screens/admin/admin_claim_detail_screen.dart
import 'package:flutter/material.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/claim_status_chip.dart';
import '../../core/utils/date_formatter.dart';

class AdminClaimDetailScreen extends StatelessWidget {
  const AdminClaimDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final claim = ModalRoute.of(context)!.settings.arguments as ClaimModel;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(claim.claimId, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ClaimStatusChip(status: claim.status, compact: false),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: 'Patient Information',
              icon: Icons.person,
              children: [
                _buildInfoRow('Name', claim.patientName),
                _buildInfoRow('Policy No', claim.policyId ?? 'N/A'),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: 'Hospital Information',
              icon: Icons.local_hospital,
              children: [
                _buildInfoRow('Name', claim.hospitalName ?? 'Not Assigned'),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: 'Treatment Details',
              icon: Icons.medical_services,
              children: [
                _buildInfoRow('Diagnosis', claim.diagnosis),
                _buildInfoRow('Treatment', claim.treatmentDescription),
                _buildInfoRow('Total Amount', 'PKR ${claim.claimAmount.toStringAsFixed(0)}'),
                if (claim.approvedAmount != null)
                  _buildInfoRow('Approved Amount', 'PKR ${claim.approvedAmount!.toStringAsFixed(2)}', valueColor: AppColors.success),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: 'Dates',
              icon: Icons.date_range,
              children: [
                _buildInfoRow('Submitted', DateFormatter.formatDateTime(claim.submittedAt ?? DateTime.now())),
                _buildInfoRow('Last Updated', DateFormatter.formatDateTime(claim.updatedAt)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          const Divider(),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500))),
          Expanded(flex: 3, child: Text(value, style: TextStyle(color: valueColor ?? AppColors.textPrimary, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}
