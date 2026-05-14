// lib/screens/patient/claim_history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/claim_status_chip.dart';
import '../../core/widgets/loading_widget.dart';
import '../../app/routes.dart';

class ClaimHistoryScreen extends StatelessWidget {
  const ClaimHistoryScreen({super.key});

  /// Map display filter label → matching statuses
  static const Map<String, List<String>> _statusGroups = {
    'pending': [
      'submitted',
      'pending_hospital_verification',
      'pending_insurance_review',
      'additional_documents_required',
    ],
    'approved': ['approved', 'payment_processing', 'paid', 'completed'],
    'rejected': ['rejected', 'hospital_rejected'],
  };

  bool _matchesFilter(ClaimModel claim, String? filter) {
    if (filter == null || filter == 'all') return true;
    final statuses = _statusGroups[filter];
    if (statuses == null) return claim.status == filter;
    return statuses.contains(claim.status);
  }

  String _titleFor(String? filter) {
    switch (filter) {
      case 'pending':  return 'Pending Claims';
      case 'approved': return 'Approved Claims';
      case 'rejected': return 'Rejected Claims';
      default:         return 'Claim History';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ModalRoute.of(context)?.settings.arguments as String?;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Error')));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_titleFor(filter)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ClaimModel>>(
        stream: context.read<ClaimProvider>().getPatientClaimsStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading claims...');
          }

          final all = snapshot.data ?? [];
          final claims = all.where((c) => _matchesFilter(c, filter)).toList();

          if (claims.isEmpty) {
            return EmptyStateWidget(
              message: filter == null ? 'No claims submitted yet' : 'No ${_titleFor(filter).toLowerCase()} found',
              icon: Icons.folder_open,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: claims.length,
            itemBuilder: (context, index) {
              final claim = claims[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(claim.claimId, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(claim.diagnosis),
                      Text('PKR ${claim.claimAmount.toStringAsFixed(0)}',
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  trailing: ClaimStatusChip(status: claim.status, compact: true),
                  onTap: () => Navigator.pushNamed(
                    context, AppRoutes.patientClaimDetail, arguments: claim),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
