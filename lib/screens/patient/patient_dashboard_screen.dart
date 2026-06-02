// lib/screens/patient/patient_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/dashboard_card.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/claim_status_chip.dart';
import '../../core/widgets/notification_badge.dart';
import '../../core/widgets/notification_listener_wrapper.dart';
import '../../app/routes.dart';

class PatientDashboardScreen extends StatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  State<PatientDashboardScreen> createState() => _PatientDashboardScreenState();
}

class _PatientDashboardScreenState extends State<PatientDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<ClaimProvider>().loadPatientStats(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final claimProvider = context.watch<ClaimProvider>();
    final user = authProvider.currentUser;

    if (user == null) return const Scaffold(body: Center(child: Text('Error: No User')));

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
        title: const Text('Patient Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          NotificationBadge(
            onTap: () => Navigator.pushNamed(context, AppRoutes.patientNotifications),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.patientProfile),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, -4)),
            ],
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.submitClaim),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Submit Claim',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
        ),
      ),
      body: NotificationListenerWrapper(
        child: RefreshIndicator(
          onRefresh: () async {
            await claimProvider.loadPatientStats(user.uid);
          },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back, ${user.fullName}!', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              StreamBuilder<List<ClaimModel>>(
                stream: claimProvider.getPatientClaimsStream(user.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingWidget(message: 'Loading your claims...');
                  }
                  
                  final claims = snapshot.data ?? [];

                  // isApproved  = approved + payment_processing + paid + completed
                  // isPending   = submitted + pending_hospital_verification + pending_insurance_review + additional_documents_required
                  // isRejected  = rejected + hospital_rejected
                  final int total    = claims.length;
                  final int approved = claims.where((c) => c.isApproved).length;
                  final int pending  = claims.where((c) => c.isPending).length;
                  final int rejected = claims.where((c) => c.isRejected).length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GridView.count(
                        shrinkWrap: true,
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.0,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          DashboardCard(
                            title: 'Total Claims',
                            value: total.toString(),
                            icon: Icons.folder,
                            color: Colors.blue,
                            onTap: () => Navigator.pushNamed(context, AppRoutes.claimHistory),
                          ),
                          DashboardCard(
                            title: 'Approved',
                            value: approved.toString(),
                            icon: Icons.check_circle,
                            color: AppColors.success,
                            onTap: () => Navigator.pushNamed(context, AppRoutes.claimHistory, arguments: 'approved'),
                          ),
                          DashboardCard(
                            title: 'Pending',
                            value: pending.toString(),
                            icon: Icons.access_time,
                            color: AppColors.warning,
                            onTap: () => Navigator.pushNamed(context, AppRoutes.claimHistory, arguments: 'pending'),
                          ),
                          DashboardCard(
                            title: 'Rejected',
                            value: rejected.toString(),
                            icon: Icons.cancel,
                            color: AppColors.error,
                            onTap: () => Navigator.pushNamed(context, AppRoutes.claimHistory, arguments: 'rejected'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Recent Claims', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          TextButton(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.claimHistory),
                            child: const Text('View All', style: TextStyle(color: AppColors.primary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (claims.isEmpty)
                        const EmptyStateWidget(message: 'No claims submitted yet', icon: Icons.folder_open)
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: claims.take(3).length,
                          itemBuilder: (context, index) {
                            final claim = claims[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(claim.claimId, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(claim.diagnosis),
                                trailing: ClaimStatusChip(status: claim.status, compact: true),
                                onTap: () {
                                  Navigator.pushNamed(context, AppRoutes.patientClaimDetail, arguments: claim);
                                },
                              ),
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    ),
  );
}
}
