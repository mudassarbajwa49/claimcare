// lib/screens/insurance/insurance_claims_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/claim_status_chip.dart';
import '../../core/widgets/loading_widget.dart';
import '../../app/routes.dart';

class InsuranceClaimsScreen extends StatelessWidget {
  const InsuranceClaimsScreen({super.key});

  static const Map<String, List<String>> _statusGroups = {
    'pending_review': ['pending_insurance_review', 'additional_documents_required'],
    'processing':     ['approved', 'payment_processing'],
    'paid':           ['paid', 'completed'],
    'rejected':       ['rejected'],
  };

  bool _matchesFilter(ClaimModel claim, String? filter) {
    if (filter == null || filter == 'all') return true;
    final statuses = _statusGroups[filter];
    if (statuses == null) return claim.status == filter;
    return statuses.contains(claim.status);
  }

  String _titleFor(String? filter) {
    switch (filter) {
      case 'pending_review': return 'Pending Review';
      case 'processing':     return 'Processing';
      case 'paid':           return 'Paid Claims';
      case 'rejected':       return 'Rejected Claims';
      default:               return 'All Claims';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ModalRoute.of(context)?.settings.arguments as String?;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_titleFor(filter)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ClaimModel>>(
        stream: context.read<ClaimProvider>().getInsuranceClaimsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading claims...');
          }

          final all = snapshot.data ?? [];
          final claims = all.where((c) => _matchesFilter(c, filter)).toList();

          // For unfiltered view, sort so pending review appears first
          if (filter == null || filter == 'all') {
            claims.sort((a, b) {
              if (a.status == 'pending_insurance_review' && b.status != 'pending_insurance_review') return -1;
              if (a.status != 'pending_insurance_review' && b.status == 'pending_insurance_review') return 1;
              return (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0));
            });
          }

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
                      Text('Amount: PKR ${claim.claimAmount.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  trailing: ClaimStatusChip(status: claim.status, compact: true),
                  onTap: () => Navigator.pushNamed(
                    context, AppRoutes.insuranceClaimDetail, arguments: claim),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
