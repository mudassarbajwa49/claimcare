// lib/screens/insurance/insurance_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/dashboard_card.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/notification_badge.dart';
import '../../core/widgets/notification_listener_wrapper.dart';
import '../../app/routes.dart';

class InsuranceDashboardScreen extends StatefulWidget {
  const InsuranceDashboardScreen({super.key});

  @override
  State<InsuranceDashboardScreen> createState() => _InsuranceDashboardScreenState();
}

class _InsuranceDashboardScreenState extends State<InsuranceDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Error')));

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.aiChat),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.auto_awesome, size: 20),
        label: const Text('AI Help', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 4,
      ),
      appBar: AppBar(
        title: const Text('Insurance Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          NotificationBadge(
            onTap: () => Navigator.pushNamed(context, AppRoutes.insuranceNotifications),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.insuranceProfile),
          ),
        ],
      ),
      body: NotificationListenerWrapper(
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome, ${user.fullName}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            StreamBuilder<List<ClaimModel>>(
              stream: context.read<ClaimProvider>().getInsuranceClaimsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(message: 'Loading stats...');
                }
                
                final claims = snapshot.data ?? [];
                final pendingReview = claims.where((c) => c.status == 'pending_insurance_review' || c.status == 'additional_documents_required').length;
                final processing = claims.where((c) => c.status == 'payment_processing' || c.status == 'approved').length;
                final paid = claims.where((c) => c.status == 'paid' || c.status == 'completed').length;
                final rejected = claims.where((c) => c.status == 'rejected').length;

                return Column(
                  children: [
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.0,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        DashboardCard(title: 'Pending Review', value: pendingReview.toString(), icon: Icons.rate_review, color: AppColors.warning, onTap: () => Navigator.pushNamed(context, AppRoutes.insuranceClaims, arguments: 'pending_review')),
                        DashboardCard(title: 'Processing', value: processing.toString(), icon: Icons.autorenew, color: Colors.blue, onTap: () => Navigator.pushNamed(context, AppRoutes.insuranceClaims, arguments: 'processing')),
                        DashboardCard(title: 'Paid', value: paid.toString(), icon: Icons.paid, color: AppColors.success, onTap: () => Navigator.pushNamed(context, AppRoutes.insuranceClaims, arguments: 'paid')),
                        DashboardCard(title: 'Rejected', value: rejected.toString(), icon: Icons.cancel, color: AppColors.error, onTap: () => Navigator.pushNamed(context, AppRoutes.insuranceClaims, arguments: 'rejected')),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Needs Review', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.insuranceClaims),
                          child: const Text('View All', style: TextStyle(color: AppColors.primary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (pendingReview == 0)
                      const EmptyStateWidget(message: 'No claims pending review', icon: Icons.check_circle_outline)
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: claims.where((c) => c.status == 'pending_insurance_review').take(5).length,
                        itemBuilder: (context, index) {
                          final pendingClaims = claims.where((c) => c.status == 'pending_insurance_review').toList();
                          final claim = pendingClaims[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(claim.claimId, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${claim.patientName} - \$${claim.totalAmount}'),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                Navigator.pushNamed(context, AppRoutes.insuranceClaimDetail, arguments: claim);
                              },
                            ),
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
}
