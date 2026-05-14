// lib/screens/hospital/assigned_claims_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/claim_status_chip.dart';
import '../../core/widgets/loading_widget.dart';
import '../../app/routes.dart';

class AssignedClaimsScreen extends StatelessWidget {
  const AssignedClaimsScreen({super.key});

  static const Map<String, List<String>> _statusGroups = {
    'pending':  ['pending_hospital_verification'],
    'verified': ['pending_insurance_review', 'approved', 'paid', 'completed', 'payment_processing', 'additional_documents_required'],
    'rejected': ['hospital_rejected'],
  };

  bool _matchesFilter(ClaimModel claim, String? filter) {
    if (filter == null || filter == 'all') return true;
    final statuses = _statusGroups[filter];
    if (statuses == null) return claim.status == filter;
    return statuses.contains(claim.status);
  }

  String _titleFor(String? filter) {
    switch (filter) {
      case 'pending':  return 'Pending Verification';
      case 'verified': return 'Verified Claims';
      case 'rejected': return 'Rejected Claims';
      default:         return 'All Assigned Claims';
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
        stream: context.read<ClaimProvider>().getHospitalClaimsStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading claims...');
          }

          final all = snapshot.data ?? [];
          final claims = all.where((c) => _matchesFilter(c, filter)).toList();

          if (claims.isEmpty) {
            return EmptyStateWidget(
              message: 'No ${_titleFor(filter).toLowerCase()} found',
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
                      Text(claim.patientName),
                      Text(claim.diagnosis, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  trailing: ClaimStatusChip(status: claim.status, compact: true),
                  onTap: () => Navigator.pushNamed(
                    context, AppRoutes.hospitalClaimDetail, arguments: claim),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
