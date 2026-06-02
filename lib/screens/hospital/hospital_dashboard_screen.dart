// lib/screens/hospital/hospital_dashboard_screen.dart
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

class HospitalDashboardScreen extends StatefulWidget {
  const HospitalDashboardScreen({super.key});

  @override
  State<HospitalDashboardScreen> createState() => _HospitalDashboardScreenState();
}

class _HospitalDashboardScreenState extends State<HospitalDashboardScreen> {
  // Stats could be loaded from claim provider, but we'll use stream for simple dashboard
  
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
        title: const Text('Hospital Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          NotificationBadge(
            onTap: () => Navigator.pushNamed(context, AppRoutes.hospitalNotifications),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.hospitalProfile),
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
              stream: context.read<ClaimProvider>().getHospitalClaimsStream(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingWidget(message: 'Loading stats...');
                }
                
                final claims = snapshot.data ?? [];
                final pending = claims.where((c) => c.status == 'pending_hospital_verification').length;
                final verified = claims.where((c) => c.status == 'pending_insurance_review' || c.status == 'approved' || c.status == 'paid' || c.status == 'completed' || c.status == 'payment_processing' || c.status == 'additional_documents_required').length;
                final rejected = claims.where((c) => c.status == 'hospital_rejected').length;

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
                        DashboardCard(title: 'Pending Verification', value: pending.toString(), icon: Icons.pending_actions, color: AppColors.warning, onTap: () => Navigator.pushNamed(context, AppRoutes.assignedClaims, arguments: 'pending')),
                        DashboardCard(title: 'Verified', value: verified.toString(), icon: Icons.verified, color: AppColors.success, onTap: () => Navigator.pushNamed(context, AppRoutes.assignedClaims, arguments: 'verified')),
                        DashboardCard(title: 'Rejected', value: rejected.toString(), icon: Icons.cancel, color: AppColors.error, onTap: () => Navigator.pushNamed(context, AppRoutes.assignedClaims, arguments: 'rejected')),
                        DashboardCard(title: 'Total Claims', value: claims.length.toString(), icon: Icons.folder, color: Colors.blue, onTap: () => Navigator.pushNamed(context, AppRoutes.assignedClaims)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Needs Verification', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.assignedClaims),
                          child: const Text('View All', style: TextStyle(color: AppColors.primary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (pending == 0)
                      const EmptyStateWidget(message: 'No claims pending verification', icon: Icons.check_circle_outline)
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: claims.where((c) => c.status == 'pending_hospital_verification').take(5).length,
                        itemBuilder: (context, index) {
                          final pendingClaims = claims.where((c) => c.status == 'pending_hospital_verification').toList();
                          final claim = pendingClaims[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(claim.claimId, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${claim.patientName} - ${claim.diagnosis}'),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                Navigator.pushNamed(context, AppRoutes.hospitalClaimDetail, arguments: claim);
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
