// lib/screens/admin/all_claims_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/claim_status_chip.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/date_formatter.dart';
import '../../app/routes.dart';

class AllClaimsScreen extends StatefulWidget {
  const AllClaimsScreen({super.key});
  @override
  State<AllClaimsScreen> createState() => _AllClaimsScreenState();
}

class _AllClaimsScreenState extends State<AllClaimsScreen> {
  String _searchQuery = '';
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('All Claims'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by Claim ID, patient, hospital...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true, fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['all', 'submitted', 'pending_hospital_verification',
                        'pending_insurance_review', 'approved', 'rejected', 'paid'].map((s) {
                      final isSelected = _filterStatus == s;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(s == 'all' ? 'All' : _shortLabel(s),
                              style: TextStyle(color: isSelected ? Colors.white : AppColors.textSecondary, fontSize: 12)),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          checkmarkColor: Colors.white,
                          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                          onSelected: (_) => setState(() => _filterStatus = s),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ClaimModel>>(
              stream: context.read<ClaimProvider>().getAllClaimsStream(),
              builder: (_, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(message: 'Loading claims...');
                }
                final all = snap.data ?? [];
                final filtered = all.where((c) {
                  final q = _searchQuery.toLowerCase();
                  final matchSearch = q.isEmpty ||
                      c.claimId.toLowerCase().contains(q) ||
                      c.patientName.toLowerCase().contains(q) ||
                      (c.hospitalName ?? '').toLowerCase().contains(q) ||
                      (c.policyId ?? '').toLowerCase().contains(q);
                  final matchStatus = _filterStatus == 'all' || c.status == _filterStatus;
                  return matchSearch && matchStatus;
                }).toList();

                if (filtered.isEmpty) {
                  return const EmptyStateWidget(message: 'No claims found.', icon: Icons.folder_open_outlined);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => _ClaimTile(claim: filtered[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _shortLabel(String s) {
    switch (s) {
      case 'submitted': return 'Submitted';
      case 'pending_hospital_verification': return 'Pending Hospital';
      case 'pending_insurance_review': return 'Pending Insurance';
      case 'approved': return 'Approved';
      case 'rejected': return 'Rejected';
      case 'paid': return 'Paid';
      default: return s;
    }
  }
}

class _ClaimTile extends StatelessWidget {
  final ClaimModel claim;
  const _ClaimTile({required this.claim});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.adminClaimDetail, arguments: claim),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: const Offset(0, 2))],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(claim.claimId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
                ClaimStatusChip(status: claim.status, compact: true),
              ],
            ),
            const SizedBox(height: 6),
            Text(claim.patientName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            Text(claim.hospitalName ?? 'N/A', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(DateFormatter.formatCurrency(claim.claimAmount),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                Text(DateFormatter.formatDate(claim.submittedAt),
                    style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
